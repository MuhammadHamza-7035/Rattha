import 'package:rattha/features/gamification/domain/badges.dart';
import 'package:rattha/features/gamification/domain/gamification_summary.dart';
import 'package:rattha/features/gamification/domain/streak.dart';
import 'package:rattha/features/gamification/domain/xp.dart';

/// Player totals captured when a study session starts.
class GamificationSnapshot {
  const GamificationSnapshot({
    required this.totalXp,
    required this.level,
    required this.streakDays,
  });

  final int totalXp;
  final int level;
  final int streakDays;
}

/// XP and streak events produced by a single answer.
class RecordedAnswer {
  const RecordedAnswer({required this.xp, required this.streakEvents});

  final int xp;
  final List<StreakEvent> streakEvents;
}

/// Everything the session summary and reward pop-ups need.
class SessionGamificationResult {
  const SessionGamificationResult({
    required this.xpEarned,
    required this.levelFrom,
    required this.levelTo,
    required this.streakDays,
    required this.newBadges,
    required this.goalHit,
  });

  final int xpEarned;
  final int levelFrom;
  final int levelTo;
  final int streakDays;
  final List<BadgeAward> newBadges;
  final bool goalHit;
}

/// Persistence contract for the gamification engine.
///
/// The implementation owns XP events, daily stats, badges and streak state.
abstract interface class GamificationRepository
    implements GamificationSummaryRepository {
  /// Current totals, used to compute a session's XP delta.
  Future<GamificationSnapshot> snapshot();

  /// Writes the answer XP and advances the streak.
  ///
  /// [reviewLogId] doubles as the XP event id so undo can delete it with the
  /// review log.
  Future<RecordedAnswer> recordAnswerXp({
    required String reviewLogId,
    required XpRating rating,
    required bool firstViewOfNewCard,
    required DateTime at,
  });

  /// Adds the session bonus (once per local day) and daily-goal bonus (once
  /// per local day), then evaluates badges.
  Future<SessionGamificationResult> finishSession({
    required GamificationSnapshot start,
    required int answeredCount,
    required DateTime startedAt,
    required DateTime at,
  });

  /// One-time v2 badge-table reconcile.
  ///
  /// Recomputes every family from history, removes stale `badges_earned`
  /// rows and stores the table version. Never shows pop-ups.
  Future<void> reconcileBadgesIfNeeded();
}
