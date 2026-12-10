import 'package:rattha/features/importer/domain/markdown_card_parser.dart';

enum SameNameDecision { merge, replace, copy }

const duplicateInFileIssue = 'Duplicate question in this import.';
const duplicateInDatabaseIssue = 'Question already exists in this deck.';

class ImportOptions {
  const ImportOptions({
    this.skipBad = true,
    this.sameNameDecision = SameNameDecision.merge,
    this.deckNameIfMissing = '',
  });

  final bool skipBad;
  final SameNameDecision sameNameDecision;
  final String deckNameIfMissing;

  ImportOptions copyWith({
    bool? skipBad,
    SameNameDecision? sameNameDecision,
    String? deckNameIfMissing,
  }) => ImportOptions(
    skipBad: skipBad ?? this.skipBad,
    sameNameDecision: sameNameDecision ?? this.sameNameDecision,
    deckNameIfMissing: deckNameIfMissing ?? this.deckNameIfMissing,
  );
}

class ImportCommitResult {
  const ImportCommitResult({
    required this.importedCards,
    required this.deckNames,
  });

  final int importedCards;
  final List<String> deckNames;
}

/// Import-specific persistence contract. Commit implementations must be atomic.
abstract interface class ImportRepository {
  Future<Set<String>> existingQuestionHashes(String deckPath);

  Future<ImportCommitResult> commitImport(
    ImportPreview preview,
    ImportOptions options,
  );
}

class ParseImport {
  const ParseImport([this._parser = const MarkdownCardParser()]);

  final MarkdownCardParser _parser;

  ImportPreview call(String text) => _parser.parse(text);
}

class DetectDuplicates {
  const DetectDuplicates(this._repository);

  final ImportRepository _repository;

  Future<ImportPreview> call(ImportPreview preview) async {
    final fileQuestions = <String, Set<String>>{};
    final dbHashes = <String, Set<String>>{};

    Future<ParsedDeckNode> markNode(
      ParsedDeckNode node,
      String parentPath,
    ) async {
      final path = parentPath.isEmpty ? node.name : '$parentPath::${node.name}';
      final seenInFile = fileQuestions.putIfAbsent(path, () => <String>{});
      final hashes = dbHashes.putIfAbsent(path, () => <String>{});
      if (hashes.isEmpty && path.trim().isNotEmpty) {
        hashes.addAll(await _repository.existingQuestionHashes(path));
      }
      final cards = <ParsedCard>[];
      for (final card in node.cards) {
        if (card.status == ParsedCardStatus.bad) {
          cards.add(card);
          continue;
        }
        final normalized = normalizeImportQuestion(card.question);
        final duplicateInFile = !seenInFile.add(normalized);
        final duplicateInDatabase = hashes.contains(normalized);
        final issues = <String>[
          if (duplicateInFile) duplicateInFileIssue,
          if (duplicateInDatabase) duplicateInDatabaseIssue,
        ];
        cards.add(
          issues.isNotEmpty
              ? card.copyWith(
                  status: ParsedCardStatus.duplicate,
                  issues: issues,
                )
              : card.copyWith(status: ParsedCardStatus.ok, issues: const []),
        );
      }
      final children = <ParsedDeckNode>[];
      for (final child in node.children) {
        children.add(await markNode(child, path));
      }
      return node.copyWith(cards: cards, children: children);
    }

    final roots = <ParsedDeckNode>[];
    for (final root in preview.tree) {
      roots.add(await markNode(root, ''));
    }
    return preview.copyWith(tree: roots);
  }
}

class UpdateParsedCard {
  const UpdateParsedCard();

  ParsedCard call(
    ParsedCard card, {
    required String question,
    required String answer,
    String? hint,
    String? source,
    List<String>? tags,
    bool? reversed,
  }) {
    final cleanQuestion = question.trim();
    final cleanAnswer = answer.trim();
    final issues = <String>[];
    if (cleanQuestion.isEmpty) issues.add('Question is empty.');
    if (cleanAnswer.isEmpty) issues.add('Answer is empty or missing.');
    return card.copyWith(
      question: cleanQuestion,
      answer: cleanAnswer,
      hint: hint,
      source: source,
      tags: tags,
      reversed: reversed,
      status: issues.isEmpty ? ParsedCardStatus.ok : ParsedCardStatus.bad,
      issues: issues,
    );
  }
}

class CommitImport {
  const CommitImport(this._repository);

  final ImportRepository _repository;

  Future<ImportCommitResult> call(
    ImportPreview preview,
    ImportOptions options,
  ) {
    if (!options.skipBad && preview.badCount > 0) {
      throw const FormatException(
        'Fix or delete all bad cards before importing, or enable skipping bad cards.',
      );
    }
    return _repository.commitImport(preview, options);
  }
}

class BuildCopyPrompt {
  const BuildCopyPrompt();

  String call() =>
      'You are making flashcards from my notes. Output ONLY a Markdown file in '
      'this exact format: #/## headings for deck and sub-deck; each card as '
      'Q: … A: … optional Hint:, Source:, Tags: (comma-separated), Reverse: '
      'true for two-way cards. Keep each answer short and atomic; put code in '
      'fenced blocks. One fact per card. No text outside the format. My notes: …';
}

String normalizeImportQuestion(String question) =>
    question.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
