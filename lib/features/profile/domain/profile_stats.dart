/// Local profile statistics contracts and calculations.
library;

import 'dart:convert';

/// One answer from the review log, with the state before that answer.
class ProfileReviewEntry {
  const ProfileReviewEntry({
    required this.reviewedAt,
    required this.rating,
    required this.previousState,
    this.cardId = '',
    this.tagsText = '',
  });

  final DateTime reviewedAt;
  final int rating;
  final String previousState;
  final String cardId;

  /// Raw JSON/text tag column of the card's note.
  final String tagsText;
}

/// Scheduling fields needed to place a card in a maturity bucket.
class ProfileCardEntry {
  const ProfileCardEntry({required this.state, required this.stability});

  final String state;
  final double? stability;
}

class DailyReviewCount {
  const DailyReviewCount({required this.day, required this.count});

  final DateTime day;
  final int count;
}

class StreakCalendarDay {
  const StreakCalendarDay({required this.day, required this.reviews});

  final DateTime day;
  final int reviews;
}

class CardMaturityBreakdown {
  const CardMaturityBreakdown({
    required this.newCards,
    required this.learning,
    required this.young,
    required this.mature,
  });

  final int newCards;
  final int learning;
  final int young;
  final int mature;

  int get total => newCards + learning + young + mature;
}

class ProfileOverview {
  ProfileOverview({
    required this.displayName,
    required this.avatarId,
    required this.isGuest,
    required this.totalXp,
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
    required this.currentStreak,
    required this.bestStreak,
    required this.cardsReviewed,
    required this.totalCards,
    required this.joinedAt,
    required List<String> showcaseBadgeIds,
  }) : showcaseBadgeIds = List.unmodifiable(showcaseBadgeIds);

  final String? displayName;
  final String avatarId;
  final bool isGuest;
  final int totalXp;
  final int level;
  final int xpInLevel;
  final int xpForNextLevel;
  final int currentStreak;
  final int bestStreak;
  final int cardsReviewed;
  final int totalCards;
  final DateTime joinedAt;
  final List<String> showcaseBadgeIds;

  ProfileOverview copyWith({
    String? displayName,
    String? avatarId,
    bool? isGuest,
    List<String>? showcaseBadgeIds,
  }) {
    return ProfileOverview(
      displayName: displayName ?? this.displayName,
      avatarId: avatarId ?? this.avatarId,
      isGuest: isGuest ?? this.isGuest,
      totalXp: totalXp,
      level: level,
      xpInLevel: xpInLevel,
      xpForNextLevel: xpForNextLevel,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      cardsReviewed: cardsReviewed,
      totalCards: totalCards,
      joinedAt: joinedAt,
      showcaseBadgeIds: showcaseBadgeIds ?? this.showcaseBadgeIds,
    );
  }
}

class ProfileStatsSnapshot {
  ProfileStatsSnapshot({
    required List<ProfileReviewEntry> reviews,
    required List<ProfileCardEntry> cards,
  }) : reviews = List.unmodifiable(reviews),
       cards = List.unmodifiable(cards);

  final List<ProfileReviewEntry> reviews;
  final List<ProfileCardEntry> cards;
}

class BadgeProgress {
  const BadgeProgress({
    required this.familyId,
    required this.value,
    required this.earnedTier,
    required this.earnedAt,
    required this.progressFrom,
    required this.nextTier,
    required this.nextThreshold,
  });

  final String familyId;
  final int value;
  final String? earnedTier;
  final DateTime? earnedAt;
  final int progressFrom;
  final String? nextTier;
  final int? nextThreshold;
}

abstract interface class ProfileRepository {
  Future<ProfileOverview> loadOverview();
  Future<ProfileStatsSnapshot> loadStats();
  Future<List<BadgeProgress>> loadBadges();
  Future<void> saveShowcaseBadgeIds(List<String> badgeIds);
}

/// Computes local-calendar-day review counts for a fixed-size trailing range.
class BuildReviewsPerDay {
  const BuildReviewsPerDay();

  List<DailyReviewCount> call(
    Iterable<ProfileReviewEntry> reviews, {
    required DateTime now,
    required int days,
  }) {
    if (days < 1) return const [];
    final end = _localDay(now);
    final start = end.subtract(Duration(days: days - 1));
    final counts = <DateTime, int>{};
    for (final review in reviews) {
      final day = _localDay(review.reviewedAt.toLocal());
      if (day.isBefore(start) || day.isAfter(end)) continue;
      counts.update(day, (count) => count + 1, ifAbsent: () => 1);
    }
    return List.unmodifiable([
      for (var index = 0; index < days; index++)
        DailyReviewCount(
          day: start.add(Duration(days: index)),
          count: counts[start.add(Duration(days: index))] ?? 0,
        ),
    ]);
  }
}

/// Creates a trailing calendar (including zero-review days) for the heatmap.
class BuildStreakCalendar {
  const BuildStreakCalendar();

  List<StreakCalendarDay> call(
    Iterable<ProfileReviewEntry> reviews, {
    required DateTime now,
    int days = 56,
  }) {
    final perDay = const BuildReviewsPerDay()(reviews, now: now, days: days);
    return List.unmodifiable([
      for (final item in perDay)
        StreakCalendarDay(day: item.day, reviews: item.count),
    ]);
  }
}

/// Good and Easy answers divided by all review-state answers over the period.
class CalculateRetentionRate {
  const CalculateRetentionRate({this.windowDays = 30});

  final int windowDays;

  double call(Iterable<ProfileReviewEntry> reviews, {required DateTime now}) {
    if (windowDays < 1) return 0;
    final start = _localDay(now).subtract(Duration(days: windowDays - 1));
    var reviewAnswers = 0;
    var remembered = 0;
    for (final review in reviews) {
      final day = _localDay(review.reviewedAt.toLocal());
      if (day.isBefore(start) || day.isAfter(_localDay(now))) continue;
      if (review.previousState != 'review') continue;
      reviewAnswers++;
      if (review.rating == 2 || review.rating == 3) remembered++;
    }
    return reviewAnswers == 0 ? 0 : remembered / reviewAnswers;
  }
}

/// Tags parsed from the note's stored tag text: split, trimmed, lowercased.
List<String> parseNoteTags(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return const [];
  final values = <String>[];
  if (text.startsWith('[')) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is String) values.add(item);
        }
      }
    } on FormatException {
      values.addAll(text.split(','));
    }
  } else {
    values.addAll(text.split(','));
  }
  final seen = <String>{};
  final normalized = <String>[];
  for (final value in values) {
    for (final piece in value.split(',')) {
      final tag = piece.trim().toLowerCase();
      if (tag.isNotEmpty && seen.add(tag)) normalized.add(tag);
    }
  }
  return List.unmodifiable(normalized);
}

/// One weak tag with its window retention, answers and distinct cards.
class WeakTag {
  const WeakTag({
    required this.tag,
    required this.retention,
    required this.reviews,
    required this.cards,
  });

  final String tag;

  /// Good + Easy divided by review-state answers, from 0 to 1.
  final double retention;

  /// Review-state answers counted in the window.
  final int reviews;

  /// Distinct cards answered for this tag in the window.
  final int cards;

  int get retentionPercent => (retention * 100).round();
}

/// Ranks tags from notes by lowest retention over a trailing window.
class GetWeakTags {
  const GetWeakTags({
    this.windowDays = 30,
    this.minReviews = 20,
    this.limit = 5,
  });

  final int windowDays;
  final int minReviews;
  final int limit;

  List<WeakTag> call(
    Iterable<ProfileReviewEntry> reviews, {
    required DateTime now,
  }) {
    if (limit <= 0 || windowDays < 1) return const [];
    final end = _localDay(now);
    final start = end.subtract(Duration(days: windowDays - 1));
    final byTag = <String, List<ProfileReviewEntry>>{};
    for (final review in reviews) {
      final day = _localDay(review.reviewedAt.toLocal());
      if (day.isBefore(start) || day.isAfter(end)) continue;
      if (review.previousState != 'review') continue;
      for (final tag in parseNoteTags(review.tagsText)) {
        byTag.putIfAbsent(tag, () => []).add(review);
      }
    }
    final retention = CalculateRetentionRate(windowDays: windowDays);
    final result = <WeakTag>[];
    for (final entry in byTag.entries) {
      final entries = entry.value;
      if (entries.length < minReviews) continue;
      final cardIds = <String>{
        for (final review in entries)
          if (review.cardId.isNotEmpty) review.cardId,
      };
      result.add(
        WeakTag(
          tag: entry.key,
          retention: retention(entries, now: now),
          reviews: entries.length,
          cards: cardIds.length,
        ),
      );
    }
    result.sort((a, b) {
      final byRetention = a.retention.compareTo(b.retention);
      if (byRetention != 0) return byRetention;
      final byReviews = b.reviews.compareTo(a.reviews);
      if (byReviews != 0) return byReviews;
      return a.tag.compareTo(b.tag);
    });
    return List.unmodifiable(result.take(limit));
  }
}

/// Counts new, learning, young-review (<21d stability), and mature-review cards.
class BreakDownCardMaturity {
  const BreakDownCardMaturity({this.matureAfterDays = 21});

  final int matureAfterDays;

  CardMaturityBreakdown call(Iterable<ProfileCardEntry> cards) {
    var newCards = 0;
    var learning = 0;
    var young = 0;
    var mature = 0;
    for (final card in cards) {
      if (card.state == 'new') {
        newCards++;
      } else if (card.state != 'review') {
        learning++;
      } else if ((card.stability ?? 0) >= matureAfterDays) {
        mature++;
      } else {
        young++;
      }
    }
    return CardMaturityBreakdown(
      newCards: newCards,
      learning: learning,
      young: young,
      mature: mature,
    );
  }
}

/// Adds or removes one earned badge from a maximum-three showcase selection.
const showcaseBadgeLimit = 3;

List<String> toggleShowcaseBadge(Iterable<String> selected, String badgeId) {
  final result = selected.toSet().take(showcaseBadgeLimit).toList();
  final familyId = badgeId.split(':').first;
  final currentForFamily = result.indexWhere(
    (selectedId) => selectedId.split(':').first == familyId,
  );
  if (currentForFamily >= 0) {
    result.removeAt(currentForFamily);
  } else if (result.length < showcaseBadgeLimit) {
    result.add(badgeId);
  }
  return List.unmodifiable(result);
}

DateTime _localDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}
