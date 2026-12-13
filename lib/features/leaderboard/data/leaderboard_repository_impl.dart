import 'dart:math' as math;

import 'package:rattha/features/leaderboard/data/leaderboard_data_source.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_repository.dart';

/// Applies the leaderboard product rules on top of a [LeaderboardDataSource]:
/// friend chunking, keyset pagination, rank counting and write splitting.
class LeaderboardRepositoryImpl implements LeaderboardRepository {
  LeaderboardRepositoryImpl(this._source, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Firestore `in` queries accept at most 30 values.
  static const friendsChunkSize = 30;

  /// Hard cap for one board page.
  static const maxPageSize = 50;

  /// Firestore rules reject larger single-write deltas.
  static const maxXpPerWrite = 2000;
  static const maxCardsPerWrite = 500;
  static const maxTimeSecsPerWrite = 8 * 60 * 60;

  /// Keeps one batch well below the 500-write limit.
  static const maxWritesPerBatch = 100;

  final LeaderboardDataSource _source;
  final DateTime Function() _clock;

  @override
  Future<LeaderboardPage> fetchTop({
    required LeaderboardScope scope,
    required LeaderboardPeriod period,
    required RankBy rankBy,
    LeaderboardCursor? cursor,
    int limit = maxPageSize,
    bool Function(String uid)? isBlocked,
  }) async {
    _requireUid();
    final pageSize = limit.clamp(1, maxPageSize);
    final periodId = period.documentId(_clock());

    if (scope == LeaderboardScope.global) {
      final rows = await _source.fetchTop(
        periodId: periodId,
        rankBy: rankBy,
        cursor: cursor,
        limit: pageSize,
      );
      final visible = rows
          .where((entry) => !(isBlocked?.call(entry.uid) ?? false))
          .toList(growable: false);
      return LeaderboardPage(
        entries: visible,
        // The cursor follows the raw last row so filtering never skips rows.
        nextCursor: rows.length >= pageSize
            ? _cursorFor(rows.last, rankBy)
            : null,
      );
    }

    final uid = _requireUid();
    final uids = [uid, ...await _visibleFriendUids(uid, isBlocked)];
    final rows = await _fetchFriendEntries(periodId, rankBy, uids);
    final visible = rows
        .where((entry) => !(isBlocked?.call(entry.uid) ?? false))
        .toList();
    _sort(visible, rankBy);

    final remaining = cursor == null
        ? visible
        : visible
              .where((entry) => _isAfterCursor(entry, rankBy, cursor))
              .toList(growable: false);
    final page = remaining.take(pageSize).toList(growable: false);
    return LeaderboardPage(
      entries: page,
      nextCursor: remaining.length > page.length && page.isNotEmpty
          ? _cursorFor(page.last, rankBy)
          : null,
    );
  }

  @override
  Future<LeaderboardRank?> fetchMyRank({
    required LeaderboardScope scope,
    required LeaderboardPeriod period,
    required RankBy rankBy,
    bool Function(String uid)? isBlocked,
  }) async {
    final uid = _requireUid();
    final periodId = period.documentId(_clock());
    final mine = await _source.fetchEntry(periodId: periodId, uid: uid);
    if (mine == null) return null;

    final myValue = mine.valueFor(rankBy);
    var ahead = 0;

    if (scope == LeaderboardScope.global) {
      ahead = await _source.countGreater(
        periodId: periodId,
        rankBy: rankBy,
        value: myValue,
      );
    } else {
      final uids = [uid, ...await _visibleFriendUids(uid, isBlocked)];
      final rows = await _fetchFriendEntries(periodId, rankBy, uids);
      ahead = rows
          .where(
            (entry) =>
                entry.uid != uid &&
                !(isBlocked?.call(entry.uid) ?? false) &&
                entry.valueFor(rankBy) > myValue,
          )
          .length;
    }

    return LeaderboardRank(rank: ahead + 1, entry: mine);
  }

  @override
  Future<void> publishProgress(
    LeaderboardProgressDelta delta, {
    DateTime? at,
  }) async {
    final uid = _source.currentUid();
    if (uid == null) return; // Guests never publish.

    final identity = await _source.fetchIdentity(uid);
    if (identity == null) return; // Profile not created yet.

    final xp = math.max(0, delta.xp);
    final cards = math.max(0, delta.cards);
    final timeSecs = math.max(0, delta.timeSecs);
    final streak = math.max(0, delta.streak ?? 0);
    if (xp == 0 && cards == 0 && timeSecs == 0 && streak == 0) return;

    final timestamp = at ?? _clock();
    var xpLeft = xp;
    var cardsLeft = cards;
    var timeLeft = timeSecs;
    final writes = <LeaderboardEntryWrite>[];

    do {
      final xpPart = math.min(xpLeft, maxXpPerWrite);
      final cardsPart = math.min(cardsLeft, maxCardsPerWrite);
      final timePart = math.min(timeLeft, maxTimeSecsPerWrite);
      final part = LeaderboardProgressDelta(
        xp: xpPart,
        cards: cardsPart,
        timeSecs: timePart,
        streak: streak,
      );
      for (final period in LeaderboardPeriod.values) {
        writes.add(
          LeaderboardEntryWrite(
            periodId: period.documentId(timestamp),
            identity: identity,
            delta: part,
            at: timestamp,
          ),
        );
      }
      xpLeft -= xpPart;
      cardsLeft -= cardsPart;
      timeLeft -= timePart;

      if (writes.length >= maxWritesPerBatch) {
        await _source.writeEntries(writes);
        writes.clear();
      }
    } while (xpLeft > 0 || cardsLeft > 0 || timeLeft > 0);

    if (writes.isNotEmpty) {
      await _source.writeEntries(writes);
    }
  }

  Future<List<String>> _visibleFriendUids(
    String uid,
    bool Function(String uid)? isBlocked,
  ) async {
    final friends = await _source.friendUids(uid);
    return friends
        .where((friendUid) => friendUid != uid)
        .where((friendUid) => !(isBlocked?.call(friendUid) ?? false))
        .toSet()
        .toList(growable: false);
  }

  Future<List<LeaderboardEntry>> _fetchFriendEntries(
    String periodId,
    RankBy rankBy,
    List<String> uids,
  ) async {
    final rows = <LeaderboardEntry>[];
    for (var start = 0; start < uids.length; start += friendsChunkSize) {
      final chunk = uids.sublist(
        start,
        math.min(start + friendsChunkSize, uids.length),
      );
      rows.addAll(
        await _source.fetchTop(
          periodId: periodId,
          rankBy: rankBy,
          limit: chunk.length,
          onlyUids: chunk,
        ),
      );
    }
    return rows;
  }

  String _requireUid() {
    final uid = _source.currentUid();
    if (uid == null) {
      throw const LeaderboardException(LeaderboardFailure.unauthenticated);
    }
    return uid;
  }

  static void _sort(List<LeaderboardEntry> entries, RankBy rankBy) {
    entries.sort((a, b) {
      final byValue = b.valueFor(rankBy).compareTo(a.valueFor(rankBy));
      return byValue != 0 ? byValue : a.uid.compareTo(b.uid);
    });
  }

  static LeaderboardCursor _cursorFor(LeaderboardEntry entry, RankBy rankBy) {
    return LeaderboardCursor(value: entry.valueFor(rankBy), uid: entry.uid);
  }

  static bool _isAfterCursor(
    LeaderboardEntry entry,
    RankBy rankBy,
    LeaderboardCursor cursor,
  ) {
    final value = entry.valueFor(rankBy);
    if (value != cursor.value) return value < cursor.value;
    return entry.uid.compareTo(cursor.uid) > 0;
  }
}
