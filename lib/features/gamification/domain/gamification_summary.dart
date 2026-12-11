/// Snapshot of the player's progress, shown on the Home tab.
///
/// Pure Dart. The real XP / level / streak engine lands in P10; until then the
/// values come from a temporary in-memory repository.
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
  /// Temporary home for the profile name until P10/P11 own the profile.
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
///
/// P10 replaces the temporary implementation with the real gamification engine.
abstract interface class GamificationSummaryRepository {
  Future<GamificationSummary> getSummary();
}
