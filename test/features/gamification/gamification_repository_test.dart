import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/decks/data/decks_local_repository.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/gamification/data/drift_gamification_repository.dart';
import 'package:rattha/features/gamification/domain/badges.dart';
import 'package:rattha/features/gamification/domain/streak.dart';
import 'package:rattha/features/gamification/domain/xp.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/features/study/data/study_repository_impl.dart';
import 'package:rattha/features/study/domain/scheduler.dart';
import 'package:rattha/features/study/domain/study_repository.dart' as study;
import 'package:rattha/features/study/domain/usecases/study_use_cases.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FixedClock implements Clock {
  _FixedClock(this.value);

  DateTime value;

  @override
  DateTime now() => value;
}

class _FakeSettings implements SettingsRepository {
  int goal = 20;

  @override
  Future<bool> isHapticsEnabled() async => true;

  @override
  Future<void> setHapticsEnabled(bool enabled) async {}

  @override
  Future<int> cardTextSizeIndex() async => 0;

  @override
  Future<void> setCardTextSizeIndex(int index) async {}

  @override
  Future<int> dailyGoal() async => goal;

  @override
  Future<void> setDailyGoal(int cards) async => goal = cards;
}

void main() {
  late AppDatabase database;
  late DriftDeckRepository decks;
  late DriftCardRepository cards;
  late DriftStudyRepository studyRepository;
  late _FakeSettings settings;
  late _FixedClock clock;
  late DriftGamificationRepository gamification;

  final now = DateTime(2026, 12, 12, 12);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase(NativeDatabase.memory());
    decks = DriftDeckRepository(database);
    cards = DriftCardRepository(database);
    studyRepository = DriftStudyRepository(database);
    settings = _FakeSettings();
    clock = _FixedClock(now);
    gamification = DriftGamificationRepository(
      database,
      settings,
      clock: clock,
    );
  });

  tearDown(() async => database.close());

  Future<Card> seedCard(String deckId, {String id = 'note-1'}) async {
    final note = Note(
      id: id,
      deckId: deckId,
      question: 'Question $id',
      answer: 'Answer $id',
      tags: const [],
      reversed: false,
      createdAt: now,
      updatedAt: now,
      contentHash: 'hash:$id',
    );
    await cards.addNote(note);
    final rows = await cards.watchByDeck(deckId).first;
    return rows.single;
  }

  Future<(study.AnswerEvent, Card)> answerGoodCard() async {
    final deck = await decks.create('Gamification');
    final card = await seedCard(deck.id);
    final answer = AnswerCard(studyRepository, const FsrsScheduler());
    final event = await answer(
      cardId: card.id,
      rating: study.Rating.good,
      now: now,
    );
    return (event!, card);
  }

  test(
    'studying records answer XP and updates level, streak and goal',
    () async {
      final (event, _) = await answerGoodCard();
      final start = await gamification.snapshot();
      final recorded = await gamification.recordAnswerXp(
        reviewLogId: event.reviewLogId,
        rating: XpRating.good,
        firstViewOfNewCard: true,
        at: now,
      );
      expect(recorded.xp, 17);
      expect(recorded.streakEvents.whereType<StreakContinued>(), hasLength(1));

      final afterAnswer = await gamification.getSummary();
      expect(afterAnswer.xpInLevel, 17);
      expect(afterAnswer.level, 1);
      expect(afterAnswer.streakDays, 1);
      expect(afterAnswer.dailyGoalDone, 1);
      expect(afterAnswer.dailyGoalTarget, 20);

      final result = await gamification.finishSession(
        start: start,
        answeredCount: 1,
        startedAt: now,
        at: now,
      );
      expect(result.xpEarned, 37); // 17 answer + 20 session
      expect(result.goalHit, isFalse);
      expect(result.levelFrom, 1);
      expect(result.levelTo, 1);

      final finalSummary = await gamification.getSummary();
      expect(finalSummary.xpInLevel, 37);
      expect(finalSummary.streakDays, 1);
    },
  );

  test('undo deletes the answer XP event', () async {
    final (event, _) = await answerGoodCard();
    await gamification.recordAnswerXp(
      reviewLogId: event.reviewLogId,
      rating: XpRating.good,
      firstViewOfNewCard: true,
      at: now,
    );
    expect((await gamification.getSummary()).xpInLevel, 17);

    final restored = await UndoLastAnswer(studyRepository)(event.reviewLogId);
    expect(restored, isNotNull);

    expect(await database.select(database.xpEvents).get(), isEmpty);
    expect((await gamification.getSummary()).xpInLevel, 0);
  });

  test('the daily-goal bonus is awarded once per day', () async {
    settings.goal = 2;
    final deck = await decks.create('Goal');
    final card = await seedCard(deck.id);
    expect(card.id, isNotEmpty);
    await database
        .into(database.dailyStats)
        .insertOnConflictUpdate(
          DailyStatsCompanion.insert(
            date: '2026-12-12',
            reviews: const Value(2),
            correct: const Value(2),
            timeMs: const Value(1000),
          ),
        );

    final start1 = await gamification.snapshot();
    final first = await gamification.finishSession(
      start: start1,
      answeredCount: 1,
      startedAt: now.add(const Duration(minutes: 1)),
      at: now,
    );
    expect(first.goalHit, isTrue);
    expect(first.xpEarned, xpSessionBonus + xpDailyGoalBonus);

    final start2 = await gamification.snapshot();
    final second = await gamification.finishSession(
      start: start2,
      answeredCount: 1,
      startedAt: now.add(const Duration(minutes: 2)),
      at: now,
    );
    expect(second.goalHit, isFalse);
    expect(second.xpEarned, 0);

    final goalEvents = await (database.select(
      database.xpEvents,
    )..where((row) => row.reason.equals('goal'))).get();
    expect(goalEvents, hasLength(1));
    final stats = await (database.select(
      database.dailyStats,
    )..where((row) => row.date.equals('2026-12-12'))).getSingle();
    expect(stats.goalHit, isTrue);
  });

  test('session bonus is awarded only once per day', () async {
    final firstStart = await gamification.snapshot();
    final first = await gamification.finishSession(
      start: firstStart,
      answeredCount: 1,
      startedAt: now,
      at: now,
    );
    expect(first.xpEarned, xpSessionBonus);

    final secondStart = await gamification.snapshot();
    final second = await gamification.finishSession(
      start: secondStart,
      answeredCount: 5,
      startedAt: now.add(const Duration(minutes: 5)),
      at: now.add(const Duration(minutes: 10)),
    );
    expect(second.xpEarned, 0);

    final nextDay = now.add(const Duration(days: 1));
    final thirdStart = await gamification.snapshot();
    final third = await gamification.finishSession(
      start: thirdStart,
      answeredCount: 1,
      startedAt: nextDay,
      at: nextDay,
    );
    expect(third.xpEarned, xpSessionBonus);

    final sessionEvents = await (database.select(
      database.xpEvents,
    )..where((row) => row.reason.equals('session'))).get();
    expect(sessionEvents, hasLength(2));
  });

  test('a freeze is consumed once and persisted across reads', () async {
    await database
        .into(database.streakState)
        .insertOnConflictUpdate(
          StreakStateCompanion.insert(
            id: 'default',
            currentStreak: const Value(14),
            bestStreak: const Value(14),
            lastReviewDate: const Value('2026-12-10'),
            freezes: const Value(2),
          ),
        );

    final events = await gamification.resolvePendingStreak(now);
    expect(events.whereType<FreezeUsed>(), hasLength(1));
    expect(events.whereType<FreezeUsed>().single.streakDays, 14);

    final again = await gamification.resolvePendingStreak(now);
    expect(again, isEmpty);

    final summary = await gamification.getSummary();
    expect(summary.streakDays, 14);
    final state = await database.select(database.streakState).getSingle();
    expect(state.freezes, 1);
    expect(state.lastReviewDate, '2026-12-11');
  });

  test('a badge is stored once and not returned again', () async {
    final deck = await decks.create('Badges');
    final card = await seedCard(deck.id);
    for (var index = 0; index < 500; index++) {
      await database
          .into(database.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              id: 'review-$index',
              cardId: card.id,
              rating: study.Rating.good.index,
              reviewedAt: now,
              durationMs: 1000,
              prevState: '{}',
              xpGained: 0,
            ),
          );
    }

    final start = await gamification.snapshot();
    final first = await gamification.finishSession(
      start: start,
      answeredCount: 0,
      startedAt: now,
      at: now,
    );
    final cardsBadge = first.newBadges
        .where((award) => award.family == BadgeFamily.cardsReviewed)
        .single;
    expect(cardsBadge.tier, BadgeTier.bronze);

    final second = await gamification.finishSession(
      start: await gamification.snapshot(),
      answeredCount: 0,
      startedAt: now.add(const Duration(minutes: 1)),
      at: now,
    );
    expect(
      second.newBadges.where(
        (award) => award.family == BadgeFamily.cardsReviewed,
      ),
      isEmpty,
    );
    final rows = await database.select(database.badgesEarned).get();
    expect(rows, hasLength(1));
  });

  test('importing 120 cards earns nothing', () async {
    final deck = await decks.create('Imported');
    for (var index = 0; index < 120; index++) {
      await cards.addNote(
        Note(
          id: 'import-$index',
          deckId: deck.id,
          question: 'Question $index',
          answer: 'Answer $index',
          tags: const [],
          reversed: false,
          createdAt: now,
          updatedAt: now,
          contentHash: 'hash:$index',
        ),
      );
    }

    final result = await gamification.finishSession(
      start: await gamification.snapshot(),
      answeredCount: 0,
      startedAt: now,
      at: now,
    );
    expect(result.newBadges, isEmpty);
    expect(await database.select(database.badgesEarned).get(), isEmpty);
  });

  test('undo removes the answer count', () async {
    final deck = await decks.create('Bulk');
    final card = await seedCard(deck.id, id: 'bulk-card');
    for (var index = 0; index < 499; index++) {
      await database
          .into(database.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              id: 'review-$index',
              cardId: card.id,
              rating: study.Rating.good.index,
              reviewedAt: now.subtract(const Duration(seconds: 1)),
              durationMs: 1000,
              prevState: '{}',
              xpGained: 0,
            ),
          );
    }
    final (event, _) = await answerGoodCard();
    await gamification.recordAnswerXp(
      reviewLogId: event.reviewLogId,
      rating: XpRating.good,
      firstViewOfNewCard: true,
      at: now,
    );
    expect(await database.select(database.reviewLogs).get(), hasLength(500));

    final restored = await UndoLastAnswer(studyRepository)(event.reviewLogId);
    expect(restored, isNotNull);
    expect(await database.select(database.reviewLogs).get(), hasLength(499));

    final result = await gamification.finishSession(
      start: await gamification.snapshot(),
      answeredCount: 0,
      startedAt: now,
      at: now,
    );
    expect(
      result.newBadges.where(
        (award) => award.family == BadgeFamily.cardsReviewed,
      ),
      isEmpty,
    );
    expect(await database.select(database.badgesEarned).get(), isEmpty);
  });

  test('reconcile removes a stale Bronze and shows no pop-up', () async {
    await database
        .into(database.badgesEarned)
        .insert(
          BadgesEarnedCompanion.insert(
            id: 'badge:streak:bronze',
            badgeId: 'streak',
            tier: 'bronze',
            earnedAt: now,
          ),
        );
    await database
        .into(database.badgesEarned)
        .insert(
          BadgesEarnedCompanion.insert(
            id: 'badge:decksCreated:bronze',
            badgeId: 'decksCreated',
            tier: 'bronze',
            earnedAt: now,
          ),
        );

    await gamification.reconcileBadgesIfNeeded();

    expect(await database.select(database.badgesEarned).get(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getInt(LocalStorageKeys.badgesTableVersion),
      badgesTableVersion,
    );

    final result = await gamification.finishSession(
      start: await gamification.snapshot(),
      answeredCount: 0,
      startedAt: now,
      at: now,
    );
    expect(result.newBadges, isEmpty);
  });
}
