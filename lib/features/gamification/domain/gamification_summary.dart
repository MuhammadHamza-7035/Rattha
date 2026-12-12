import 'package:rattha/features/gamification/domain/streak.dart';

/// Snapshot of the player's progress, shown on the Home tab.
///
/// Pure Dart. Values come from the Drift-backed gamification engine.
class GamificationSummary {
  const GamificationSummary({
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
    required this.streakDays,
    required this.dailyGoalDone,
    required this.dailyGoalTarget,
    this.displayName,
  });

  /// Current level (1-based).
  final int level;

  /// XP earned inside [level].
  final int xpInLevel;

  /// XP needed to finish [level].
  final int xpForNextLevel;

  /// Consecutive days with at least one review.
  final int streakDays;

  /// Reviews completed today.
  final int dailyGoalDone;

  /// Reviews required to hit today's goal.
  final int dailyGoalTarget;

  /// Local profile name, or `null` when there is none yet.
  ///
  /// Filled by the Profile feature in P11.
  final String? displayName;

  GamificationSummary copyWith({
    int? level,
    int? xpInLevel,
    int? xpForNextLevel,
    int? streakDays,
    int? dailyGoalDone,
    int? dailyGoalTarget,
    String? displayName,
  }) {
    return GamificationSummary(
      level: level ?? this.level,
      xpInLevel: xpInLevel ?? this.xpInLevel,
      xpForNextLevel: xpForNextLevel ?? this.xpForNextLevel,
      streakDays: streakDays ?? this.streakDays,
      dailyGoalDone: dailyGoalDone ?? this.dailyGoalDone,
      dailyGoalTarget: dailyGoalTarget ?? this.dailyGoalTarget,
      displayName: displayName ?? this.displayName,
    );
  }
}

/// Source of the XP, level, streak, and daily-goal numbers.
abstract interface class GamificationSummaryRepository {
  Future<GamificationSummary> getSummary();

  /// Resolves a streak that was broken while the app was closed.
  ///
  /// Returns the events that should be shown as pop-ups (freeze used or streak
  /// lost). The state is persisted so the same event is not emitted twice.
  Future<List<StreakEvent>> resolvePendingStreak(DateTime now);
}
