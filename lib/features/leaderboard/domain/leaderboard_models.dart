/// Leaderboard period. Each period maps to its own Firestore document
/// (`leaderboards/{wireName}_{periodKey}/entries/{uid}`).
enum LeaderboardPeriod { daily, weekly, monthly, allTime }

/// Metric the board is ordered by.
enum RankBy { xp, cards, streak, time }

/// Who is included in the board.
enum LeaderboardScope { friends, global }

extension LeaderboardPeriodX on LeaderboardPeriod {
  /// Stable lowercase identifier used in the Firestore document id.
  String get wireName => switch (this) {
    LeaderboardPeriod.daily => 'daily',
    LeaderboardPeriod.weekly => 'weekly',
    LeaderboardPeriod.monthly => 'monthly',
    LeaderboardPeriod.allTime => 'alltime',
  };

  /// Period key derived from the device's local calendar.
  ///
  /// - daily: `2026-12-10`
  /// - weekly: ISO-8601 week, `2026-W50`
  /// - monthly: `2026-12`
  /// - all-time: `all`
  String keyFor(DateTime date) => switch (this) {
    LeaderboardPeriod.daily => _dateKey(date),
    LeaderboardPeriod.weekly => isoWeekKey(date),
    LeaderboardPeriod.monthly => _monthKey(date),
    LeaderboardPeriod.allTime => 'all',
  };

  /// Full document id, for example `weekly_2026-W50`.
  String documentId(DateTime date) => '${wireName}_${keyFor(date)}';
}

extension RankByX on RankBy {
  /// Firestore field that stores this metric.
  String get fieldName => switch (this) {
    RankBy.xp => 'xp',
    RankBy.cards => 'cards',
    RankBy.streak => 'streak',
    RankBy.time => 'timeSecs',
  };
}

/// Daily key in the device's local calendar (`2026-12-10`).
String _dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// Monthly key in the device's local calendar (`2026-12`).
String _monthKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  return '${date.year}-$month';
}

/// ISO-8601 week key (`2026-W50`).
///
/// The week belongs to the year of its Thursday, so 29 Dec 2025 starts
/// `2026-W01`. Day arithmetic uses UTC to avoid DST-shortened days.
String isoWeekKey(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final thursday = day.add(Duration(days: 4 - day.weekday));
  final weekYear = thursday.year;

  // Thursday of ISO week 1 is the Thursday of the week containing Jan 4.
  final jan4 = DateTime.utc(weekYear, 1, 4);
  final weekOneThursday = jan4.add(Duration(days: 4 - jan4.weekday));
  final week = 1 + thursday.difference(weekOneThursday).inDays ~/ 7;

  return '$weekYear-W${week.toString().padLeft(2, '0')}';
}

/// One row of a leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.uid,
    required this.username,
    required this.avatarId,
    required this.xp,
    required this.cards,
    required this.streak,
    required this.timeSecs,
    required this.updatedAt,
  });

  final String uid;
  final String username;
  final String avatarId;
  final int xp;
  final int cards;
  final int streak;
  final int timeSecs;
  final DateTime updatedAt;

  int valueFor(RankBy rankBy) => switch (rankBy) {
    RankBy.xp => xp,
    RankBy.cards => cards,
    RankBy.streak => streak,
    RankBy.time => timeSecs,
  };
}

/// Cursor for keyset pagination. Matches `orderBy(value desc, uid asc)`.
class LeaderboardCursor {
  const LeaderboardCursor({required this.value, required this.uid});

  final int value;
  final String uid;

  @override
  bool operator ==(Object other) =>
      other is LeaderboardCursor && other.value == value && other.uid == uid;

  @override
  int get hashCode => Object.hash(value, uid);
}

/// One page of the top list plus the cursor for the next page.
class LeaderboardPage {
  const LeaderboardPage({required this.entries, this.nextCursor});

  final List<LeaderboardEntry> entries;
  final LeaderboardCursor? nextCursor;

  bool get hasMore => nextCursor != null;
}

/// The signed-in user's position on one board.
class LeaderboardRank {
  const LeaderboardRank({required this.rank, required this.entry});

  /// One-based rank. `1` is the top entry.
  final int rank;
  final LeaderboardEntry entry;
}

/// What the device publishes after a study session.
///
/// `xp`, `cards` and `timeSecs` are positive increments; [streak] is the
/// current absolute streak length.
class LeaderboardProgressDelta {
  const LeaderboardProgressDelta({
    this.xp = 0,
    this.cards = 0,
    this.timeSecs = 0,
    this.streak,
  });

  final int xp;
  final int cards;
  final int timeSecs;
  final int? streak;
}

/// Public identity denormalised onto each leaderboard row.
class LeaderboardIdentity {
  const LeaderboardIdentity({
    required this.uid,
    required this.username,
    required this.avatarId,
  });

  final String uid;
  final String username;
  final String avatarId;
}

/// One period document write produced by `publishProgress`.
class LeaderboardEntryWrite {
  const LeaderboardEntryWrite({
    required this.periodId,
    required this.identity,
    required this.delta,
    required this.at,
  });

  final String periodId;
  final LeaderboardIdentity identity;
  final LeaderboardProgressDelta delta;
  final DateTime at;
}

enum LeaderboardFailure { unauthenticated, offline, notConfigured, unknown }

class LeaderboardException implements Exception {
  const LeaderboardException(this.failure, [this.message]);

  final LeaderboardFailure failure;
  final String? message;

  @override
  String toString() =>
      'LeaderboardException($failure${message == null ? '' : ': $message'})';
}
