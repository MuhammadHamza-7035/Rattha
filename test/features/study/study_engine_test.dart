import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/core/utils/duration_label.dart';
import 'package:rattha/features/decks/data/decks_local_repository.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/study/data/study_repository_impl.dart';
import 'package:rattha/features/study/domain/scheduler.dart';
import 'package:rattha/features/study/domain/study_repository.dart' as study;
import 'package:rattha/features/study/domain/usecases/study_use_cases.dart';

void main() {
  late AppDatabase database;
  late DriftDeckRepository decks;
  late DriftCardRepository cards;
  late DriftStudyRepository studyRepository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    decks = DriftDeckRepository(database);
    cards = DriftCardRepository(database);
    studyRepository = DriftStudyRepository(database);
  });

  tearDown(() async => database.close());

  test(
    'FSRS intervals increase by rating and honor configured learning steps',
    () {
      const scheduler = FsrsScheduler();
      final now = DateTime.utc(2026, 12, 10, 12);
      final card = _card('new-card', state: 'new', due: now);
      final preview = scheduler.preview(card, now, const ScheduleParams());
      expect(preview[study.Rating.again], lessThan(preview[study.Rating.hard]));
      expect(preview[study.Rating.hard], lessThan(preview[study.Rating.good]));
      expect(preview[study.Rating.good], lessThan(preview[study.Rating.easy]));

      final custom = scheduler.apply(
        card,
        study.Rating.good,
        now,
        const ScheduleParams(
          learningSteps: [Duration(minutes: 2), Duration(minutes: 20)],
        ),
      );
      expect(custom.interval, const Duration(minutes: 20));
      expect(
        scheduler
            .apply(
              card,
              study.Rating.again,
              now,
              const ScheduleParams(
                learningSteps: [Duration(minutes: 2), Duration(minutes: 20)],
              ),
            )
            .interval,
        const Duration(minutes: 2),
      );
    },
  );

  test('higher retention schedules a review sooner', () {
    const scheduler = FsrsScheduler();
    final now = DateTime.utc(2026, 12, 10, 12);
    final card = _card(
      'review-card',
      state: 'review',
      due: now,
      stability: 12,
      difficulty: 5,
      lastReview: now.subtract(const Duration(days: 10)),
      reps: 4,
    );
    final lowerRetention = scheduler.apply(
      card,
      study.Rating.good,
      now,
      const ScheduleParams(desiredRetention: 0.75),
    );
    final higherRetention = scheduler.apply(
      card,
      study.Rating.good,
      now,
      const ScheduleParams(desiredRetention: 0.95),
    );
    expect(higherRetention.interval, lessThan(lowerRetention.interval));
  });

  test('undo restores the exact card state and removes its log', () async {
    final deck = await decks.create('Undo');
    final note = await cards.addNote(_note(deck.id, id: 'undo-note'));
    final before = (await cards.watchByDeck(deck.id).first).single;
    final cardRow = (await database.select(database.cards).get()).single;
    final domainCard = _cardFromRow(cardRow);
    final answer = AnswerCard(studyRepository, const FsrsScheduler());
    final event = await answer(
      cardId: before.id,
      rating: study.Rating.good,
      now: DateTime.utc(2026, 12, 10, 12),
    );
    expect(event, isNotNull);
    expect(await database.select(database.reviewLogs).get(), hasLength(1));

    final restored = await UndoLastAnswer(studyRepository)(event!.reviewLogId);

    expect(restored, isNotNull);
    _expectSameCard(restored!, domainCard);
    expect(await database.select(database.reviewLogs).get(), isEmpty);
    expect(await database.select(database.dailyStats).get(), isEmpty);
    expect(await database.select(database.xpEvents).get(), isEmpty);
    expect(note.id, domainCard.noteId);
  });

  test(
    'queue includes descendants, excludes suspended cards, and enforces limits',
    () async {
      final root = await decks.create('Root');
      final child = await decks.create('Child', parentId: root.id);
      await decks.updateSettings(
        root.id,
        const DeckSettings(newPerDay: 1, maxReviewsPerDay: 1),
      );
      final newInRoot = await cards.addNote(_note(root.id, id: 'new-root'));
      final newInChild = await cards.addNote(_note(child.id, id: 'new-child'));
      final oldReview = await cards.addNote(_note(child.id, id: 'old-review'));
      final suspended = await cards.addNote(_note(child.id, id: 'suspended'));
      await _setCardState(database, oldReview.id, 'review');
      await _setCardState(database, suspended.id, 'review', suspended: true);

      final queue = await BuildStudyQueue(studyRepository, random: Random(1))(
        deckId: root.id,
        now: DateTime.now().add(const Duration(minutes: 1)),
      );
      expect(queue.any((card) => card.noteId == oldReview.id), isTrue);
      expect(
        queue,
        hasLength(2),
      ); // one review and one new card across the subtree
      expect(queue.any((card) => card.noteId == suspended.id), isFalse);
      expect(queue.where((card) => card.state == 'new'), hasLength(1));
      expect(queue.where((card) => card.state == 'review'), hasLength(1));
      expect(newInRoot.id, isNotEmpty);
      expect(newInChild.id, isNotEmpty);
    },
  );

  test('daily queue caps subtract reviews already completed today', () async {
    final deck = await decks.create('Daily caps');
    await decks.updateSettings(
      deck.id,
      const DeckSettings(newPerDay: 1, maxReviewsPerDay: 1),
    );
    final newNote = await cards.addNote(_note(deck.id, id: 'first-new'));
    final secondNew = await cards.addNote(_note(deck.id, id: 'second-new'));
    final reviewNote = await cards.addNote(_note(deck.id, id: 'first-review'));
    final secondReview = await cards.addNote(
      _note(deck.id, id: 'second-review'),
    );
    await _setCardState(database, reviewNote.id, 'review');
    await _setCardState(database, secondReview.id, 'review');
    final now = DateTime.now();

    final firstQueue = await BuildStudyQueue(studyRepository)(
      deckId: deck.id,
      now: now,
    );
    expect(firstQueue, hasLength(2));
    final freshCard = firstQueue.firstWhere((card) => card.state == 'new');
    final answer = AnswerCard(studyRepository, const FsrsScheduler());
    await answer(cardId: freshCard.id, rating: study.Rating.again, now: now);
    final answeredReview = firstQueue.firstWhere(
      (card) => card.state == 'review',
    );
    await answer(
      cardId: answeredReview.id,
      rating: study.Rating.good,
      now: now,
    );

    final afterAnswers = await BuildStudyQueue(studyRepository)(
      deckId: deck.id,
      now: now,
    );
    expect(afterAnswers, isEmpty);
    expect(newNote.id, isNotEmpty);
    expect(secondNew.id, isNotEmpty);
  });

  test('Quick 5 returns up to five due cards oldest due first', () async {
    final first = await decks.create('First');
    final second = await decks.create('Second');
    final now = DateTime.now().add(const Duration(minutes: 1));
    for (var index = 0; index < 12; index++) {
      final deck = index.isEven ? first : second;
      final note = await cards.addNote(_note(deck.id, id: 'due-$index'));
      await _setCardState(
        database,
        note.id,
        'review',
        due: now.subtract(Duration(hours: 12 - index)),
      );
    }
    final suspended = await cards.addNote(
      _note(first.id, id: 'suspended-quick'),
    );
    await _setCardState(
      database,
      suspended.id,
      'review',
      due: now.subtract(const Duration(days: 30)),
      suspended: true,
    );

    final queue = await BuildQuickQueue(studyRepository)(now: now);

    expect(queue, hasLength(5));
    expect(queue.map((card) => card.noteId), [
      'due-0',
      'due-1',
      'due-2',
      'due-3',
      'due-4',
    ]);
    expect(queue.any((card) => card.suspended), isFalse);
    for (var index = 1; index < queue.length; index++) {
      expect(queue[index].due.isBefore(queue[index - 1].due), isFalse);
    }
  });

  test('Quick 5 fills missing due slots with new cards', () async {
    final deck = await decks.create('Mixed');
    final now = DateTime.now().add(const Duration(minutes: 1));
    for (var index = 0; index < 3; index++) {
      final note = await cards.addNote(_note(deck.id, id: 'review-$index'));
      await _setCardState(
        database,
        note.id,
        'review',
        due: now.subtract(Duration(hours: 3 - index)),
      );
    }
    for (var index = 0; index < 4; index++) {
      await cards.addNote(_note(deck.id, id: 'new-$index'));
    }

    final queue = await BuildQuickQueue(studyRepository)(now: now);

    expect(queue, hasLength(5));
    expect(queue.take(3).map((card) => card.noteId), [
      'review-0',
      'review-1',
      'review-2',
    ]);
    expect(queue.skip(3).where((card) => card.state == 'new'), hasLength(2));
  });

  test('Quick 5 is empty when no card is available', () async {
    final deck = await decks.create('Empty');
    final now = DateTime.now();
    final suspended = await cards.addNote(_note(deck.id, id: 'suspended-only'));
    await _setCardState(
      database,
      suspended.id,
      'review',
      due: now.subtract(const Duration(days: 1)),
      suspended: true,
    );
    final future = await cards.addNote(_note(deck.id, id: 'future-review'));
    await _setCardState(
      database,
      future.id,
      'review',
      due: now.add(const Duration(days: 2)),
    );

    final queue = await BuildQuickQueue(studyRepository)(now: now);

    expect(queue, isEmpty);
  });

  test('Quick 5 respects deck daily limits', () async {
    final deck = await decks.create('Limited');
    await decks.updateSettings(
      deck.id,
      const DeckSettings(newPerDay: 1, maxReviewsPerDay: 1),
    );
    final now = DateTime.now().add(const Duration(minutes: 1));
    for (var index = 0; index < 2; index++) {
      final note = await cards.addNote(_note(deck.id, id: 'limit-$index'));
      await _setCardState(
        database,
        note.id,
        'review',
        due: now.subtract(Duration(hours: 2 - index)),
      );
    }
    await cards.addNote(_note(deck.id, id: 'limit-new'));

    final queue = await BuildQuickQueue(studyRepository)(now: now);

    expect(queue, hasLength(2));
    expect(queue.where((card) => card.state == 'new'), hasLength(1));
    expect(queue.first.noteId, 'limit-0');
  });

  test('tag filter studies due cards with that tag across all decks', () async {
    final first = await decks.create('First');
    final second = await decks.create('Second');
    final now = DateTime.now().add(const Duration(minutes: 1));

    final firstGraphs = await cards.addNote(
      _note(first.id, id: 'first-graphs', tags: const ['Graphs']),
    );
    await _setCardState(
      database,
      firstGraphs.id,
      'review',
      due: now.subtract(const Duration(hours: 4)),
    );
    final secondGraphs = await cards.addNote(
      _note(second.id, id: 'second-graphs', tags: const ['  GRAPHS ']),
    );
    await _setCardState(
      database,
      secondGraphs.id,
      'review',
      due: now.subtract(const Duration(hours: 3)),
    );
    final futureGraphs = await cards.addNote(
      _note(second.id, id: 'future-graphs', tags: const ['graphs']),
    );
    await _setCardState(
      database,
      futureGraphs.id,
      'review',
      due: now.add(const Duration(days: 2)),
    );
    final otherTag = await cards.addNote(
      _note(second.id, id: 'other-tag', tags: const ['trees']),
    );
    await _setCardState(
      database,
      otherTag.id,
      'review',
      due: now.subtract(const Duration(hours: 5)),
    );
    final suspendedGraphs = await cards.addNote(
      _note(first.id, id: 'suspended-graphs', tags: const ['graphs']),
    );
    await _setCardState(
      database,
      suspendedGraphs.id,
      'review',
      due: now.subtract(const Duration(hours: 6)),
      suspended: true,
    );

    final queue = await BuildStudyQueue(studyRepository)(
      tag: ' Graphs ',
      now: now,
    );

    expect(queue.map((card) => card.noteId), ['first-graphs', 'second-graphs']);

    final anyway = await BuildStudyQueue(studyRepository)(
      tag: 'graphs',
      ignoreDue: true,
      now: now,
    );
    expect(anyway.map((card) => card.noteId), contains('future-graphs'));
    expect(anyway.any((card) => card.noteId == 'other-tag'), isFalse);
  });

  test('duration labels use compact units', () {
    expect(durationLabel(const Duration(seconds: 20)), '<1m');
    expect(durationLabel(const Duration(minutes: 10)), '10m');
    expect(durationLabel(const Duration(hours: 3)), '3h');
    expect(durationLabel(const Duration(days: 1)), '1d');
    expect(durationLabel(const Duration(days: 14)), '2w');
    expect(durationLabel(const Duration(days: 90)), '3mo');
    expect(durationLabel(const Duration(days: 365)), '1y');
  });
}

Future<void> _setCardState(
  AppDatabase database,
  String noteId,
  String state, {
  bool suspended = false,
  DateTime? due,
}) async {
  await (database.update(
    database.cards,
  )..where((row) => row.noteId.equals(noteId))).write(
    CardsCompanion(
      state: Value(state),
      due: Value(due ?? DateTime.now().subtract(const Duration(days: 1))),
      stability: const Value(10),
      difficulty: const Value(5),
      lastReview: Value(DateTime.now().subtract(const Duration(days: 10))),
      reps: const Value(3),
      suspended: Value(suspended),
    ),
  );
}

Note _note(String deckId, {required String id, List<String> tags = const []}) {
  final now = DateTime.now();
  return Note(
    id: id,
    deckId: deckId,
    question: 'Question $id',
    answer: 'Answer $id',
    tags: tags,
    reversed: false,
    createdAt: now,
    updatedAt: now,
    contentHash: 'hash:$id',
  );
}

Card _card(
  String id, {
  required String state,
  required DateTime due,
  double? stability,
  double? difficulty,
  DateTime? lastReview,
  int reps = 0,
}) => Card(
  id: id,
  noteId: 'note:$id',
  direction: 'forward',
  state: state,
  due: due,
  stability: stability,
  difficulty: difficulty,
  lastReview: lastReview,
  reps: reps,
  lapses: 0,
  suspended: false,
  learningStep: 0,
);

Card _cardFromRow(CardRow row) => Card(
  id: row.id,
  noteId: row.noteId,
  direction: row.direction,
  state: row.state,
  due: row.due,
  stability: row.stability,
  difficulty: row.difficulty,
  lastReview: row.lastReview,
  reps: row.reps,
  lapses: row.lapses,
  suspended: row.suspended,
  learningStep: row.learningStep,
);

void _expectSameCard(Card actual, Card expected) {
  expect(actual.id, expected.id);
  expect(actual.noteId, expected.noteId);
  expect(actual.direction, expected.direction);
  expect(actual.state, expected.state);
  expect(actual.due, expected.due);
  expect(actual.stability, expected.stability);
  expect(actual.difficulty, expected.difficulty);
  expect(actual.lastReview, expected.lastReview);
  expect(actual.reps, expected.reps);
  expect(actual.lapses, expected.lapses);
  expect(actual.suspended, expected.suspended);
  expect(actual.learningStep, expected.learningStep);
}
