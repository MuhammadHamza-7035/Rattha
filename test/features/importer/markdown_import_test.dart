import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/importer/data/drift_import_repository.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';

void main() {
  const parser = ParseImport();
  late AppDatabase database;
  late DriftImportRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftImportRepository(database);
  });

  tearDown(() async => database.close());

  test('sample fixture reports 3 ok, 1 duplicate, and 1 bad card', () async {
    final source = await File('test/fixtures/sample.md').readAsString();
    final parsed = parser(source);
    final preview = await DetectDuplicates(_EmptyImportRepository())(parsed);

    expect(preview.okCount, 3);
    expect(preview.duplicateCount, 1);
    expect(preview.badCount, 1);
    expect(preview.hasTopHeading, isTrue);
    expect(preview.tree.single.name, 'Algorithms');
    expect(preview.tree.single.children.map((node) => node.name), [
      'Graphs',
      'Sorting',
    ]);
  });

  test('keys and headings inside fenced code are opaque', () {
    final preview = parser('''
# Deck
Q: Explain the literal format
A: The block contains:
```text
Q: this is not a card
# this is not a deck
```
''');

    expect(preview.okCount, 1);
    expect(preview.tree.single.cards, hasLength(1));
    expect(preview.tree.single.children, isEmpty);
    expect(
      preview.tree.single.cards.single.answer,
      contains('Q: this is not a card'),
    );
  });

  test('headings build nested deck nodes', () {
    final preview = parser('''
# Root
## Child
### Grandchild
Q: Question
A: Answer
''');
    final root = preview.tree.single;

    expect(root.name, 'Root');
    expect(root.children.single.name, 'Child');
    expect(root.children.single.children.single.name, 'Grandchild');
    expect(
      root.children.single.children.single.cards.single.question,
      'Question',
    );
  });

  test(
    'supports a missing top heading and names that deck at commit',
    () async {
      final preview = parser('Q: Question\nA: Answer');

      expect(preview.hasTopHeading, isFalse);
      expect(preview.tree.single.name, '');
      await CommitImport(repository)(
        preview,
        const ImportOptions(deckNameIfMissing: 'Named deck'),
      );
      expect(
        (await database.select(database.decks).get()).single.name,
        'Named deck',
      );
    },
  );

  test('is BOM and CRLF tolerant', () {
    final preview = parser('\uFEFF# Deck\r\nQ: Question\r\nA: First\r\nsecond');

    expect(preview.okCount, 1);
    expect(preview.tree.single.cards.single.answer, 'First\nsecond');
  });

  test('unclosed fenced block makes its card bad', () {
    final preview = parser('# Deck\nQ: Question\nA: answer\n~~~\nQ: hidden');

    expect(preview.badCount, 1);
    expect(
      preview.tree.single.cards.single.issues,
      contains('Code fence is not closed.'),
    );
  });

  test('empty source returns a friendly format error', () {
    expect(
      () => parser('\uFEFF \r\n  '),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('Markdown file is empty'),
        ),
      ),
    );
  });

  test(
    'database duplicate detection uses deck path and normalized question',
    () async {
      await _commit('# Deck\nQ: Same   question\nA: Answer', repository);
      final preview = await DetectDuplicates(repository)(
        parser('# Deck\nQ:  SAME question \nA: Different answer'),
      );

      expect(preview.duplicateCount, 1);
      expect(preview.okCount, 0);
    },
  );

  test('reversed import creates forward and reverse cards', () async {
    await _commit('# Deck\nQ: Question\nA: Answer\nReverse: yes', repository);

    final cards = await database.select(database.cards).get();
    expect(cards.map((card) => card.direction).toSet(), {'forward', 'reverse'});
  });

  test('Merge adds only missing questions to an existing deck', () async {
    await _commit('# Deck\nQ: Existing\nA: First', repository);
    final preview = await DetectDuplicates(repository)(
      parser('# Deck\nQ: Existing\nA: Changed\nQ: Additional\nA: New'),
    );
    final result = await CommitImport(repository)(
      preview,
      const ImportOptions(sameNameDecision: SameNameDecision.merge),
    );

    expect(result.importedCards, 1);
    expect(
      (await database.select(database.notes).get()).map(
        (note) => note.question,
      ),
      containsAll(['Existing', 'Additional']),
    );
  });

  test('Replace removes the old deck notes and review progress', () async {
    await _commit('# Deck\nQ: Old\nA: Old answer', repository);
    final oldCard = (await database.select(database.cards).get()).single;
    await database
        .into(database.reviewLogs)
        .insert(
          ReviewLogsCompanion.insert(
            id: 'old-review',
            cardId: oldCard.id,
            rating: 3,
            reviewedAt: DateTime(2026),
            durationMs: 1200,
            prevState: 'new',
            xpGained: 12,
          ),
        );
    final replacementPreview = await DetectDuplicates(repository)(
      parser('# Deck\nQ: Old\nA: Old answer'),
    );
    final result = await CommitImport(repository)(
      replacementPreview,
      const ImportOptions(sameNameDecision: SameNameDecision.replace),
    );

    expect(result.importedCards, 1);
    expect(
      (await database.select(database.notes).get()).single.question,
      'Old',
    );
    expect(await database.select(database.reviewLogs).get(), isEmpty);
  });

  test('Copy appends the first available numbered deck name', () async {
    await _commit('# Deck\nQ: Existing\nA: Answer', repository);
    final copyPreview = await DetectDuplicates(repository)(
      parser('# Deck\nQ: Existing\nA: Answer'),
    );
    await CommitImport(repository)(
      copyPreview,
      const ImportOptions(sameNameDecision: SameNameDecision.copy),
    );

    expect(
      (await database.select(database.decks).get()).map((deck) => deck.name),
      containsAll(['Deck', 'Deck (2)']),
    );
    expect(await database.select(database.notes).get(), hasLength(2));
  });

  test('500 cards parse in under 500 ms', () {
    final source = StringBuffer('# Deck\n');
    for (var index = 0; index < 500; index++) {
      source.writeln('Q: Question $index\nA: Answer $index');
    }
    final watch = Stopwatch()..start();
    final preview = parser(source.toString());
    watch.stop();

    expect(preview.okCount, 500);
    expect(watch.elapsedMilliseconds, lessThan(500));
  });

  test('Copy Prompt matches the specified wording', () {
    expect(
      const BuildCopyPrompt()(),
      'You are making flashcards from my notes. Output ONLY a Markdown file in '
      'this exact format: #/## headings for deck and sub-deck; each card as '
      'Q: … A: … optional Hint:, Source:, Tags: (comma-separated), Reverse: '
      'true for two-way cards. Keep each answer short and atomic; put code in '
      'fenced blocks. One fact per card. No text outside the format. My notes: …',
    );
  });
}

Future<void> _commit(
  String text,
  ImportRepository repository, {
  ImportOptions options = const ImportOptions(),
}) => CommitImport(repository)(const ParseImport()(text), options);

class _EmptyImportRepository implements ImportRepository {
  @override
  Future<ImportCommitResult> commitImport(
    ImportPreview preview,
    ImportOptions options,
  ) async => const ImportCommitResult(importedCards: 0, deckNames: []);

  @override
  Future<Set<String>> existingQuestionHashes(String deckPath) async => {};
}
