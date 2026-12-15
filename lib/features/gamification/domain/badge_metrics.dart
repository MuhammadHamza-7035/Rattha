/// Pure-Dart badge metric calculators (see `docs/badges.md`).
///
/// Inputs are plain snapshots of `review_logs`, `cards` and `daily_stats`;
/// no Flutter, Drift or SharedPreferences imports are allowed here.
library;

import 'package:rattha/features/gamification/domain/badges.dart';

/// Each answer's duration is capped at 60 seconds for Time Invested.
const int maxBadgeAnswerDurationMs = 60000;

/// Consecutive answers split into a new session after a gap over 30 minutes.
const Duration maxBadgeSessionGap = Duration(minutes: 30);

const int perfectSessionMinCards = 20;
const int perfectSessionMinAccuracyPercent = 95;
const int marathonSessionMinCards = 50;
const int retentionWindowDays = 30;
const int retentionMinReviews = 300;
const int masteredIntervalDays = 21;
const int timeOfDayMinReviews = 10;
const int decksStudiedMinReviews = 50;

/// One answer from `review_logs` plus scheduling context for that card.
class BadgeReviewEntry {
  const BadgeReviewEntry({
    required this.cardId,
    required this.rating,
    required this.reviewedAt,
    required this.durationMs,
    this.previousState = 'new',
    this.previousInterval,
    this.rootDeckId,
  });

  final String cardId;

  /// Rating index: 0 Again, 1 Hard, 2 Good, 3 Easy.
  final int rating;
  final DateTime reviewedAt;
  final int durationMs;

  /// Card state before this answer (`new`, `learning`, `review`, ...).
  final String previousState;

  /// The interval the card had before this answer, when known.
  final Duration? previousInterval;

  /// Top-level deck that owns the card, used by Decks Studied.
  final String? rootDeckId;
}

/// Scheduling fields from one `cards` row.
class BadgeCardEntry {
  const BadgeCardEntry({
    required this.id,
    required this.state,
    required this.due,
    this.lastReview,
  });

  final String id;
  final String state;
  final DateTime due;
  final DateTime? lastReview;

  /// Current scheduled interval, or null for an unseen card.
  Duration? get currentInterval {
    if (state == 'new' || lastReview == null) return null;
    return due.difference(lastReview!);
  }
}

/// One local-day row from `daily_stats`.
class BadgeDailyStatEntry {
  const BadgeDailyStatEntry({required this.date, required this.goalHit});

  final String date;
  final bool goalHit;
}

/// Total real answers (Undo deletes the log, so undone answers are absent).
int totalAnswers(Iterable<BadgeReviewEntry> reviews) => reviews.length;

/// Best consecutive local calendar day streak.
///
/// [storedBestStreak] comes from `streak_state` and includes freeze-covered
/// days, which are not present in `review_logs`.
int bestStreakDays(
  Iterable<BadgeReviewEntry> reviews, {
  int storedBestStreak = 0,
}) {
  final days = <DateTime>{};
  for (final review in reviews) {
    days.add(_localDayKey(review.reviewedAt));
  }
  final sorted = days.toList()..sort();
  var best = 0;
  var current = 0;
  DateTime? previous;
  for (final day in sorted) {
    if (previous == null || day.difference(previous).inDays != 1) {
      current = 1;
    } else {
      current++;
    }
    if (current > best) best = current;
    previous = day;
  }
  return best > storedBestStreak ? best : storedBestStreak;
}

/// Distinct cards that ever reached an interval of at least 21 days.
///
/// Uses each card's current interval plus the interval recorded before every
/// logged answer, so a card keeps counting after it later lapses.
int masteredCards(
  Iterable<BadgeCardEntry> cards,
  Iterable<BadgeReviewEntry> reviews,
) {
  const threshold = Duration(days: masteredIntervalDays);
  final mastered = <String>{};
  for (final card in cards) {
    final interval = card.currentInterval;
    if (interval != null && interval >= threshold) mastered.add(card.id);
  }
  for (final review in reviews) {
    final interval = review.previousInterval;
    if (review.previousState != 'new' &&
        interval != null &&
        interval >= threshold) {
      mastered.add(review.cardId);
    }
  }
  return mastered.length;
}

/// Days whose `daily_stats` row has `goal_hit = true`.
int goalDays(Iterable<BadgeDailyStatEntry> dailyStats) =>
    dailyStats.where((stat) => stat.goalHit).length;

/// Days with at least 10 reviews between 00:00 and 04:59 local time.
int nightOwlDays(Iterable<BadgeReviewEntry> reviews) =>
    _timeOfDayQualifiedDays(reviews, startHour: 0, endHour: 5);

/// Days with at least 10 reviews between 05:00 and 07:59 local time.
int earlyBirdDays(Iterable<BadgeReviewEntry> reviews) =>
    _timeOfDayQualifiedDays(reviews, startHour: 5, endHour: 8);

/// Top-level decks with at least 50 reviews done in them.
int decksStudied(Iterable<BadgeReviewEntry> reviews) {
  final counts = <String, int>{};
  for (final review in reviews) {
    final deckId = review.rootDeckId;
    if (deckId == null) continue;
    counts.update(deckId, (count) => count + 1, ifAbsent: () => 1);
  }
  return counts.values.where((count) => count >= decksStudiedMinReviews).length;
}

/// Total study hours, with every answer duration capped at 60 seconds.
int studyHours(Iterable<BadgeReviewEntry> reviews) {
  var totalMs = 0;
  for (final review in reviews) {
    final duration = review.durationMs < 0 ? 0 : review.durationMs;
    totalMs += duration > maxBadgeAnswerDurationMs
        ? maxBadgeAnswerDurationMs
        : duration;
  }
  return totalMs ~/ Duration.millisecondsPerHour;
}

/// Splits answers into sessions: a new session starts after a gap > 30 min.
List<List<BadgeReviewEntry>> splitSessions(
  Iterable<BadgeReviewEntry> reviews, {
  Duration maxGap = maxBadgeSessionGap,
}) {
  final sorted = reviews.toList()
    ..sort((a, b) => a.reviewedAt.compareTo(b.reviewedAt));
  final sessions = <List<BadgeReviewEntry>>[];
  var current = <BadgeReviewEntry>[];
  DateTime? previous;
  for (final review in sorted) {
    if (previous != null && review.reviewedAt.difference(previous) > maxGap) {
      if (current.isNotEmpty) sessions.add(List.unmodifiable(current));
      current = <BadgeReviewEntry>[];
    }
    current.add(review);
    previous = review.reviewedAt;
  }
  if (current.isNotEmpty) sessions.add(List.unmodifiable(current));
  return List.unmodifiable(sessions);
}

/// Sessions of at least 20 cards with at least 95% Good/Easy accuracy.
int perfectSessions(Iterable<BadgeReviewEntry> reviews) {
  var count = 0;
  for (final session in splitSessions(reviews)) {
    if (session.length < perfectSessionMinCards) continue;
    final remembered = session.where(_isRemembered).length;
    if (remembered * 100 >= perfectSessionMinAccuracyPercent * session.length) {
      count++;
    }
  }
  return count;
}

/// Sessions of at least 50 cards.
int marathonSessions(Iterable<BadgeReviewEntry> reviews) {
  var count = 0;
  for (final session in splitSessions(reviews)) {
    if (session.length >= marathonSessionMinCards) count++;
  }
  return count;
}

/// 30-day retention percentage, or 0 when fewer than 300 review-state
/// answers fall inside the window.
///
/// Only answers whose card was in `review` state before the answer count;
/// Good/Easy (ratings 2/3) count as remembered.
int retentionPercent(
  Iterable<BadgeReviewEntry> reviews, {
  required DateTime now,
}) {
  final end = _localDayKey(now);
  final start = end.subtract(const Duration(days: retentionWindowDays - 1));
  var answers = 0;
  var remembered = 0;
  for (final review in reviews) {
    if (review.previousState != 'review') continue;
    final day = _localDayKey(review.reviewedAt);
    if (day.isBefore(start) || day.isAfter(end)) continue;
    answers++;
    if (_isRemembered(review)) remembered++;
  }
  if (answers < retentionMinReviews) return 0;
  return (remembered * 100) ~/ answers;
}

/// Computes the full v2 badge stats snapshot from domain entry lists.
BadgeStats computeBadgeStats({
  required Iterable<BadgeReviewEntry> reviews,
  required Iterable<BadgeCardEntry> cards,
  required Iterable<BadgeDailyStatEntry> dailyStats,
  required DateTime now,
  int storedBestStreak = 0,
}) {
  final reviewList = reviews.toList(growable: false);
  return BadgeStats(
    streakDays: bestStreakDays(reviewList, storedBestStreak: storedBestStreak),
    cardsReviewed: totalAnswers(reviewList),
    cardsMastered: masteredCards(cards, reviewList),
    goalsHit: goalDays(dailyStats),
    nightOwlDays: nightOwlDays(reviewList),
    earlyBirdDays: earlyBirdDays(reviewList),
    decksStudied: decksStudied(reviewList),
    studyHours: studyHours(reviewList),
    perfectSessions: perfectSessions(reviewList),
    marathonSessions: marathonSessions(reviewList),
    retentionPercent: retentionPercent(reviewList, now: now),
  );
}

int _timeOfDayQualifiedDays(
  Iterable<BadgeReviewEntry> reviews, {
  required int startHour,
  required int endHour,
}) {
  final counts = <String, int>{};
  for (final review in reviews) {
    final local = review.reviewedAt.toLocal();
    if (local.hour < startHour || local.hour >= endHour) continue;
    final key = '${local.year}-${local.month}-${local.day}';
    counts.update(key, (count) => count + 1, ifAbsent: () => 1);
  }
  return counts.values.where((count) => count >= timeOfDayMinReviews).length;
}

bool _isRemembered(BadgeReviewEntry review) =>
    review.rating == 2 || review.rating == 3;

/// UTC-normalized local calendar day, avoiding DST differences.
DateTime _localDayKey(DateTime value) {
  final local = value.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}
