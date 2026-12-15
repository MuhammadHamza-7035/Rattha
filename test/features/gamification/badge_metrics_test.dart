import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/gamification/domain/badge_metrics.dart';
import 'package:rattha/features/gamification/domain/badges.dart';

BadgeReviewEntry _review({
  String cardId = 'card-1',
  int rating = 2,
  DateTime? at,
  int durationMs = 1000,
  String previousState = 'review',
  Duration? previousInterval,
  String? rootDeckId = 'deck-1',
}) {
  return BadgeReviewEntry(
    cardId: cardId,
    rating: rating,
    reviewedAt: at ?? DateTime(2026, 12, 12, 12),
    durationMs: durationMs,
    previousState: previousState,
    previousInterval: previousInterval,
    rootDeckId: rootDeckId,
  );
}

void main() {
  test('total answers counts review logs only', () {
    expect(totalAnswers(const []), 0);
    expect(totalAnswers([_review(), _review()]), 2);
  });

  test('cards without reviews earn nothing (120 imported cards)', () {
    final cards = [
      for (var index = 0; index < 120; index++)
        BadgeCardEntry(
          id: 'card-$index',
          state: 'new',
          due: DateTime(2026, 12, 12),
        ),
    ];
    final stats = computeBadgeStats(
      reviews: const [],
      cards: cards,
      dailyStats: const [],
      now: DateTime(2026, 12, 12),
    );
    expect(stats.cardsReviewed, 0);
    expect(stats.cardsMastered, 0);
    expect(evaluateBadges(stats), isEmpty);
  });

  test('mastered cards count each card once even after it lapses', () {
    final cards = [
      BadgeCardEntry(
        id: 'mastered-current',
        state: 'review',
        due: DateTime(2026, 2, 2),
        lastReview: DateTime(2026, 1, 12),
      ),
      BadgeCardEntry(
        id: 'lapsed',
        state: 'relearning',
        due: DateTime(2026, 1, 13),
        lastReview: DateTime(2026, 1, 12),
      ),
      BadgeCardEntry(
        id: 'young',
        state: 'review',
        due: DateTime(2026, 1, 30),
        lastReview: DateTime(2026, 1, 12),
      ),
    ];
    final reviews = [
      _review(
        cardId: 'lapsed',
        previousState: 'review',
        previousInterval: const Duration(days: 21),
      ),
      _review(
        cardId: 'lapsed',
        previousState: 'review',
        previousInterval: const Duration(days: 30),
      ),
    ];
    expect(masteredCards(cards, reviews), 2);
  });

  test('night owl and early bird count distinct days with 10 reviews', () {
    final night = [
      for (var index = 0; index < 9; index++)
        _review(at: DateTime(2026, 12, 12, 1, index)),
    ];
    expect(nightOwlDays(night), 0);
    night.add(_review(at: DateTime(2026, 12, 12, 4, 59)));
    expect(nightOwlDays(night), 1);
    expect(
      nightOwlDays([...night, _review(at: DateTime(2026, 12, 12, 23))]),
      1,
    );

    final early = [
      for (var index = 0; index < 10; index++)
        _review(at: DateTime(2026, 12, 11, 5, index)),
    ];
    expect(earlyBirdDays(early), 1);
    expect(
      earlyBirdDays([...early, _review(at: DateTime(2026, 12, 11, 8))]),
      1,
    );
  });

  test('decks studied counts top-level decks with at least 50 reviews', () {
    final reviews = [
      for (var index = 0; index < 50; index++) _review(rootDeckId: 'root-a'),
      for (var index = 0; index < 49; index++) _review(rootDeckId: 'root-b'),
      for (var index = 0; index < 50; index++) _review(rootDeckId: null),
    ];
    expect(decksStudied(reviews), 1);
  });

  test('study hours cap each answer at 60 seconds', () {
    final capped = [
      for (var index = 0; index < 300; index++) _review(durationMs: 90000),
    ];
    expect(studyHours(capped), 5);
    expect(studyHours(capped.take(299)), 4);
  });

  test('sessions split only when the gap is over 30 minutes', () {
    final start = DateTime(2026, 12, 12, 10);
    final reviews = [
      _review(at: start),
      _review(at: start.add(const Duration(minutes: 20))),
      _review(at: start.add(const Duration(minutes: 50))),
      _review(at: start.add(const Duration(minutes: 80, seconds: 1))),
    ];
    final sessions = splitSessions(reviews);
    expect(sessions, hasLength(2));
    expect(sessions.first, hasLength(3));
    expect(sessions.last, hasLength(1));
  });

  test('perfect sessions require 20 cards and 95% accuracy', () {
    final start = DateTime(2026, 12, 12, 10);
    final perfect = [
      for (var index = 0; index < 19; index++)
        _review(at: start.add(Duration(minutes: index))),
      _review(at: start.add(const Duration(minutes: 19)), rating: 0),
    ];
    expect(perfectSessions(perfect), 1);

    final belowAccuracy = [
      for (var index = 0; index < 18; index++)
        _review(at: start.add(Duration(minutes: index))),
      for (var index = 18; index < 20; index++)
        _review(at: start.add(Duration(minutes: index)), rating: 0),
    ];
    expect(perfectSessions(belowAccuracy), 0);

    final tooShort = [
      for (var index = 0; index < 19; index++)
        _review(at: start.add(Duration(minutes: index))),
    ];
    expect(perfectSessions(tooShort), 0);
  });

  test('marathon sessions require 50 cards in one session', () {
    final start = DateTime(2026, 12, 12, 10);
    final fifty = [
      for (var index = 0; index < 50; index++)
        _review(at: start.add(Duration(seconds: index * 30))),
    ];
    expect(marathonSessions(fifty), 1);
    expect(marathonSessions(fifty.take(49)), 0);
  });

  test('retention below 300 review-state answers earns nothing', () {
    final now = DateTime(2026, 12, 12, 12);
    final below = [
      for (var index = 0; index < 299; index++)
        _review(
          at: now.subtract(Duration(minutes: index)),
          previousState: 'review',
        ),
    ];
    expect(retentionPercent(below, now: now), 0);
    final stats = computeBadgeStats(
      reviews: below,
      cards: const [],
      dailyStats: const [],
      now: now,
    );
    expect(stats.retentionPercent, 0);
    expect(
      evaluateBadges(stats)
          .where((award) => award.family == BadgeFamily.retention),
      isEmpty,
    );
  });

  test('retention counts only review-state Good/Easy answers in 30 days', () {
    final now = DateTime(2026, 12, 12, 12);
    final reviews = [
      for (var index = 0; index < 240; index++)
        _review(
          at: now.subtract(Duration(minutes: index)),
          rating: 2,
          previousState: 'review',
        ),
      for (var index = 0; index < 60; index++)
        _review(
          at: now.subtract(Duration(minutes: index)),
          rating: 0,
          previousState: 'review',
        ),
      // Excluded: learning state and older than the 30-day window.
      for (var index = 0; index < 50; index++)
        _review(
          at: now.subtract(Duration(minutes: index)),
          rating: 3,
          previousState: 'learning',
        ),
      for (var index = 0; index < 50; index++)
        _review(
          at: now.subtract(const Duration(days: 40)),
          rating: 3,
          previousState: 'review',
        ),
    ];
    expect(retentionPercent(reviews, now: now), 80);
    final award = evaluateBadges(const BadgeStats(retentionPercent: 80))
        .where((item) => item.family == BadgeFamily.retention)
        .single;
    expect(award.tier, BadgeTier.bronze);
  });

  test('best streak uses consecutive local days and stored freeze streak', () {
    final reviews = [
      _review(at: DateTime(2026, 12, 10, 9)),
      _review(at: DateTime(2026, 12, 11, 9)),
      _review(at: DateTime(2026, 12, 12, 9)),
    ];
    expect(bestStreakDays(reviews), 3);
    expect(bestStreakDays(reviews, storedBestStreak: 9), 9);
  });
}
