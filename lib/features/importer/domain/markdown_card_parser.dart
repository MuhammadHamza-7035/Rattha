/// Status assigned to a parsed card during validation and duplicate detection.
enum ParsedCardStatus { ok, bad, duplicate }

/// One imported note. [issues] contains user-readable validation messages.
class ParsedCard {
  ParsedCard({
    required this.question,
    required this.answer,
    this.hint,
    this.source,
    List<String> tags = const [],
    this.reversed = false,
    this.status = ParsedCardStatus.ok,
    List<String> issues = const [],
  }) : tags = List.unmodifiable(tags),
       issues = List.unmodifiable(issues);

  final String question;
  final String answer;
  final String? hint;
  final String? source;
  final List<String> tags;
  final bool reversed;
  final ParsedCardStatus status;
  final List<String> issues;

  ParsedCard copyWith({
    String? question,
    String? answer,
    Object? hint = _unchanged,
    Object? source = _unchanged,
    List<String>? tags,
    bool? reversed,
    ParsedCardStatus? status,
    List<String>? issues,
  }) => ParsedCard(
    question: question ?? this.question,
    answer: answer ?? this.answer,
    hint: identical(hint, _unchanged) ? this.hint : hint as String?,
    source: identical(source, _unchanged) ? this.source : source as String?,
    tags: List.unmodifiable(tags ?? this.tags),
    reversed: reversed ?? this.reversed,
    status: status ?? this.status,
    issues: List.unmodifiable(issues ?? this.issues),
  );
}

const _unchanged = Object();

/// A deck in the imported heading hierarchy.
class ParsedDeckNode {
  ParsedDeckNode({
    required this.name,
    List<ParsedDeckNode> children = const [],
    List<ParsedCard> cards = const [],
  }) : children = List.unmodifiable(children),
       cards = List.unmodifiable(cards);

  final String name;
  final List<ParsedDeckNode> children;
  final List<ParsedCard> cards;

  ParsedDeckNode copyWith({
    String? name,
    List<ParsedDeckNode>? children,
    List<ParsedCard>? cards,
  }) => ParsedDeckNode(
    name: name ?? this.name,
    children: children ?? this.children,
    cards: cards ?? this.cards,
  );
}

/// The immutable result of parsing and validating an import.
class ImportPreview {
  ImportPreview({
    required List<ParsedDeckNode> tree,
    required this.hasTopHeading,
  }) : tree = List.unmodifiable(tree);

  final List<ParsedDeckNode> tree;
  final bool hasTopHeading;

  int get okCount =>
      _cards.where((card) => card.status == ParsedCardStatus.ok).length;
  int get badCount =>
      _cards.where((card) => card.status == ParsedCardStatus.bad).length;
  int get duplicateCount =>
      _cards.where((card) => card.status == ParsedCardStatus.duplicate).length;

  Iterable<ParsedCard> get _cards => _walkCards(tree);

  ImportPreview copyWith({List<ParsedDeckNode>? tree, bool? hasTopHeading}) =>
      ImportPreview(
        tree: tree ?? this.tree,
        hasTopHeading: hasTopHeading ?? this.hasTopHeading,
      );
}

Iterable<ParsedCard> _walkCards(Iterable<ParsedDeckNode> nodes) sync* {
  for (final node in nodes) {
    yield* node.cards;
    yield* _walkCards(node.children);
  }
}

final _lineEndingPattern = RegExp(r'\r\n|\n|\r');
final _fenceOpeningPattern = RegExp(r'^ {0,3}(`{3,}|~{3,})');
final _headingPattern = RegExp(r'^(#{1,})[ \t]+(.+?)\s*#*\s*$');
final _fieldPattern = RegExp(
  r'^(Q|A|Hint|Source|Tags|Reverse):[ \t]*(.*)$',
  caseSensitive: false,
);

/// Line-based parser for the Markdown grammar in docs/import-format.md.
class MarkdownCardParser {
  const MarkdownCardParser();

  ImportPreview parse(String source) {
    final text = source.startsWith('\uFEFF') ? source.substring(1) : source;
    if (text.trim().isEmpty) {
      throw const FormatException(
        'The Markdown file is empty. Add a deck heading and at least one Q:/A: card.',
      );
    }

    final roots = <_DeckBuilder>[];
    final headingStack = <_DeckBuilder>[];
    final fieldLines = <String, List<String>>{};
    _DeckBuilder? activeDeck;
    var activeField = '';
    var hasTopHeading = false;
    String? fenceCharacter;
    var fenceLength = 0;
    var hasCard = false;

    void appendToCurrentField(String line) {
      if (hasCard && activeField.isNotEmpty) {
        fieldLines.putIfAbsent(activeField, () => []).add(line);
      }
    }

    void finishCard({bool unclosedFence = false}) {
      if (!hasCard || activeDeck == null) return;
      final question = (fieldLines['q'] ?? const <String>[]).join('\n').trim();
      final answer = (fieldLines['a'] ?? const <String>[]).join('\n').trim();
      final issues = <String>[];
      if (question.isEmpty) issues.add('Question is empty.');
      if (answer.isEmpty) issues.add('Answer is empty or missing.');
      if (unclosedFence) issues.add('Code fence is not closed.');
      final tags = (fieldLines['tags'] ?? const <String>[])
          .join('\n')
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList(growable: false);
      final reverseValue = (fieldLines['reverse'] ?? const <String>[])
          .join('\n')
          .trim()
          .toLowerCase();
      activeDeck.cards.add(
        ParsedCard(
          question: question,
          answer: answer,
          hint: _optionalField(fieldLines['hint']),
          source: _optionalField(fieldLines['source']),
          tags: tags,
          reversed: reverseValue == 'true' || reverseValue == 'yes',
          status: issues.isEmpty ? ParsedCardStatus.ok : ParsedCardStatus.bad,
          issues: issues,
        ),
      );
      hasCard = false;
      activeField = '';
      fieldLines.clear();
    }

    final lines = text.split(_lineEndingPattern);
    for (final line in lines) {
      if (fenceCharacter != null) {
        appendToCurrentField(line);
        final indentation = line.length - line.trimLeft().length;
        final trimmedLine = line.trim();
        var markerLength = 0;
        while (markerLength < trimmedLine.length &&
            trimmedLine[markerLength] == fenceCharacter) {
          markerLength++;
        }
        if (indentation <= 3 &&
            markerLength >= fenceLength &&
            trimmedLine.substring(markerLength).trim().isEmpty) {
          fenceCharacter = null;
          fenceLength = 0;
        }
        continue;
      }

      final fenceMatch = _fenceOpeningPattern.firstMatch(line);
      if (fenceMatch != null) {
        appendToCurrentField(line);
        final marker = fenceMatch.group(1)!;
        fenceCharacter = marker[0];
        fenceLength = marker.length;
        continue;
      }

      final heading = _headingPattern.firstMatch(line);
      if (heading != null) {
        finishCard();
        final level = heading.group(1)!.length;
        final name = heading.group(2)!.trim();
        final node = _DeckBuilder(name);
        while (headingStack.length >= level) {
          headingStack.removeLast();
        }
        if (headingStack.isEmpty) {
          roots.add(node);
        } else {
          headingStack.last.children.add(node);
        }
        headingStack.add(node);
        activeDeck = node;
        if (level == 1) hasTopHeading = true;
        continue;
      }

      final field = _fieldPattern.firstMatch(line);
      if (field != null) {
        final key = field.group(1)!.toLowerCase();
        if (key == 'q') {
          finishCard();
          activeDeck ??= _implicitDeck(roots);
          hasCard = true;
          fieldLines.clear();
        } else if (!hasCard) {
          continue;
        }
        activeField = key;
        fieldLines[key] = [field.group(2)!];
        continue;
      }

      if (!hasCard) continue;
      activeDeck ??= _implicitDeck(roots);
      appendToCurrentField(line);
    }

    finishCard(unclosedFence: fenceCharacter != null);
    return ImportPreview(
      tree: roots.map((node) => node.freeze()).toList(growable: false),
      hasTopHeading: hasTopHeading,
    );
  }

  static _DeckBuilder _implicitDeck(List<_DeckBuilder> roots) {
    final node = _DeckBuilder('');
    roots.add(node);
    return node;
  }
}

String? _optionalField(List<String>? lines) {
  if (lines == null) return null;
  final value = lines.join('\n').trim();
  return value.isEmpty ? null : value;
}

class _DeckBuilder {
  _DeckBuilder(this.name);

  final String name;
  final List<_DeckBuilder> children = [];
  final List<ParsedCard> cards = [];

  ParsedDeckNode freeze() => ParsedDeckNode(
    name: name,
    children: children.map((child) => child.freeze()).toList(growable: false),
    cards: cards,
  );
}
