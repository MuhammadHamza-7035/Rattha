import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/decks/data/decks_local_repository.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';

void main() {
  late AppDatabase database;
  late DriftDeckRepository decks;
  late DriftCardRepository cards;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    decks = DriftDeckRepository(database);
    cards = DriftCardRepository(database);
  });

  tearDown(() async => database.close());

  test(
    'tree counts are aggregated in SQL and exclude suspended cards',
    () async {
      final root = await decks.create('Root');
      final child = await decks.create('Child', parentId: root.id);
      final dueNote = await cards.addNote(_note(child.id, id: 'due-note'));
      await cards.addNote(_note(child.id, id: 'new-note'));
      final learningNote = await cards.addNote(
        _note(child.id, id: 'learning-note'),
      );
      final suspendedNote = await cards.addNote(
        _note(child.id, id: 'suspended-note'),
      );

      await _setCardState(database, dueNote.id, state: 'review');
      await _setCardState(database, learningNote.id, state: 'learning');
      await _setCardState(
        database,
        suspendedNote.id,
        state: 'review',
        suspended: true,
      );

      final tree = await decks.watchTree().first;
      expect(tree.single.dueCount, 2);
      expect(tree.single.newCount, 1);
      expect(tree.single.learningCount, 1);
      expect(tree.single.children.single.deck.id, child.id);
      expect(tree.single.children.single.dueCount, 2);
    },
  );

  test('null child settings inherit each value from the parent', () async {
    final parent = await decks.create('Parent');
    final child = await decks.create('Child', parentId: parent.id);
    await decks.updateSettings(
      parent.id,
      const DeckSettings(
        newPerDay: 12,
        maxReviewsPerDay: 80,
        shuffleNew: true,
        shuffleReviews: false,
        targetRetention: 0.9,
      ),
    );
    await decks.updateSettings(child.id, const DeckSettings(newPerDay: null));

    final effective = await decks.getEffectiveSettings(child.id);
    expect(effective.newPerDay, 12);
    expect(effective.maxReviewsPerDay, 80);
    expect(effective.shuffleNew, isTrue);
    expect(effective.shuffleReviews, isFalse);
    expect(effective.targetRetention, 0.9);
  });

  test(
    'editing a reversed note keeps both cards on the updated note',
    () async {
      final deck = await decks.create('Deck');
      final note = await cards.addNote(
        _note(deck.id, id: 'pair', reversed: true),
      );
      expect(await _cardsFor(database, note.id), hasLength(2));

      await cards.updateNote(
        note.copyWith(question: 'Updated question', answer: 'Updated answer'),
      );

      expect(await _cardsFor(database, note.id), hasLength(2));
      final results = await cards
          .watchByDeck(deck.id, search: 'Updated question')
          .first;
      expect(results, hasLength(2));
    },
  );

  test(
    'deleting a parent deck cascades through decks, notes, and cards',
    () async {
      final parent = await decks.create('Parent');
      final child = await decks.create('Child', parentId: parent.id);
      final note = await cards.addNote(_note(child.id, id: 'cascade-note'));

      await decks.delete(parent.id);

      expect(await database.select(database.decks).get(), isEmpty);
      expect(await database.select(database.notes).get(), isEmpty);
      expect(await database.select(database.cards).get(), isEmpty);
      expect(await cards.findByContentHash(note.contentHash), isNull);
    },
  );

  test('findByContentHash returns the matching note', () async {
    final deck = await decks.create('Deck');
    final inserted = await cards.addNote(
      _note(deck.id, id: 'hash-note', contentHash: 'sha256:example'),
    );

    final found = await cards.findByContentHash('sha256:example');
    expect(found?.id, inserted.id);
    expect(await cards.findByContentHash('missing'), isNull);
  });

  test('watchDeckCards joins note content for both directions', () async {
    final deck = await decks.create('Deck');
    await cards.addNote(_note(deck.id, id: 'forward-only'));
    await cards.addNote(_note(deck.id, id: 'reversed', reversed: true));

    final entries = await cards.watchDeckCards(deck.id).first;
    expect(entries, hasLength(3));
    expect(
      entries.where((entry) => entry.card.direction == 'reverse'),
      hasLength(1),
    );
    final reversedEntry = entries.firstWhere(
      (entry) => entry.card.direction == 'reverse',
    );
    expect(reversedEntry.note.question, 'Question reversed');
    expect(reversedEntry.note.reversed, isTrue);

    final found = await cards.findCard(entries.first.card.id);
    expect(found?.note.question, entries.first.note.question);
    expect(await cards.findCard('missing'), isNull);
  });

  test('deleting a note removes both of its cards', () async {
    final deck = await decks.create('Deck');
    final note = await cards.addNote(
      _note(deck.id, id: 'delete-me', reversed: true),
    );
    expect(await _cardsFor(database, note.id), hasLength(2));

    await cards.delete(note.id);

    expect(await _cardsFor(database, note.id), isEmpty);
    expect(await database.select(database.notes).get(), isEmpty);
  });
}

Future<List<CardRow>> _cardsFor(AppDatabase database, String noteId) =>
    (database.select(
      database.cards,
    )..where((row) => row.noteId.equals(noteId))).get();

Future<void> _setCardState(
  AppDatabase database,
  String noteId, {
  required String state,
  bool suspended = false,
}) async {
  await (database.update(
    database.cards,
  )..where((row) => row.noteId.equals(noteId))).write(
    CardsCompanion(
      state: Value(state),
      due: Value(DateTime.now().subtract(const Duration(days: 1))),
      suspended: Value(suspended),
    ),
  );
}

Note _note(
  String deckId, {
  required String id,
  bool reversed = false,
  String? contentHash,
}) {
  final now = DateTime.now();
  return Note(
    id: id,
    deckId: deckId,
    question: 'Question $id',
    answer: 'Answer $id',
    tags: const ['sample'],
    reversed: reversed,
    createdAt: now,
    updatedAt: now,
    contentHash: contentHash ?? 'hash:$id',
  );
}
