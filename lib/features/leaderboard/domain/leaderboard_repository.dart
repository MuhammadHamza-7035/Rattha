import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';

/// Read/write contract for online leaderboards.
///
/// Domain stays pure: implementations translate Firestore errors into
/// [LeaderboardException] so the UI never sees raw SDK exceptions.
abstract interface class LeaderboardRepository {
  /// Loads one page ordered by [rankBy] descending.
  ///
  /// [isBlocked] is the P15 hook: when a block list exists, pass a predicate
  /// that hides blocked users in both directions. Callers may request pages of
  /// up to 50 entries; the screen pages in increments of 20.
  Future<LeaderboardPage> fetchTop({
    required LeaderboardScope scope,
    required LeaderboardPeriod period,
    required RankBy rankBy,
    LeaderboardCursor? cursor,
    int limit = 50,
    bool Function(String uid)? isBlocked,
  });

  /// Rank of the signed-in user, or `null` when they have no entry yet.
  Future<LeaderboardRank?> fetchMyRank({
    required LeaderboardScope scope,
    required LeaderboardPeriod period,
    required RankBy rankBy,
    bool Function(String uid)? isBlocked,
  });

  /// Publishes the deltas of one finished session to every period board.
  ///
  /// No-op for guests. Firestore offline persistence queues the writes when
  /// the device is offline; the next session publishes fresh deltas.
  Future<void> publishProgress(LeaderboardProgressDelta delta, {DateTime? at});
}
