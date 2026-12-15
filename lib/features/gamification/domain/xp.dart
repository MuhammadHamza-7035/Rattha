/// XP values, level costs and level progress.
///
/// Pure Dart: no Flutter, Drift or Firebase imports.
library;

/// Base XP awarded for one answer, before the first-view bonus.
const int xpAgain = 3;
const int xpHard = 7;
const int xpGood = 12;
const int xpEasy = 15;

/// Extra XP for the first time a new card is viewed.
const int xpFirstViewBonus = 5;

/// Bonus for the first completed study session of each local day.
///
/// Quick 5 earns normal per-answer XP and counts toward the daily goal and
/// streak, but subsequent sessions on the same day receive no session bonus.
const int xpSessionBonus = 20;

/// Bonus for reaching the daily goal. Awarded at most once per local day.
const int xpDailyGoalBonus = 50;

/// The answer quality used by the XP engine.
///
/// Kept inside the gamification domain so it does not depend on the study
/// feature; the study layer maps its rating enum onto this one.
enum XpRating { again, hard, good, easy }

/// XP earned for one answer.
///
/// [firstViewOfNewCard] adds the one-off bonus when the answered card was in
/// the `new` state before the answer.
int xpForAnswer(XpRating rating, {required bool firstViewOfNewCard}) {
  final base = switch (rating) {
    XpRating.again => xpAgain,
    XpRating.hard => xpHard,
    XpRating.good => xpGood,
    XpRating.easy => xpEasy,
  };
  return base + (firstViewOfNewCard ? xpFirstViewBonus : 0);
}

/// XP required to go from [level] to `level + 1`.
///
/// `100 · level` up to level 10, then `1000 + 300 · (level − 10)`.
int levelStepCost(int level) {
  if (level <= 0) return 0;
  return level <= 10 ? 100 * level : 1000 + 300 * (level - 10);
}

/// Current level plus the XP earned inside it.
class XpProgress {
  const XpProgress({
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
  });

  /// One-based level.
  final int level;

  /// XP already earned inside [level].
  final int xpInLevel;

  /// XP required to finish [level] and reach `level + 1`.
  final int xpForNextLevel;

  double get fraction =>
      xpForNextLevel <= 0 ? 0 : (xpInLevel / xpForNextLevel).clamp(0.0, 1.0);
}

/// Resolves total XP into the current level and progress inside it.
XpProgress xpProgressFor(int totalXp) {
  var remaining = totalXp < 0 ? 0 : totalXp;
  var level = 1;
  while (remaining >= levelStepCost(level)) {
    remaining -= levelStepCost(level);
    level++;
  }
  return XpProgress(
    level: level,
    xpInLevel: remaining,
    xpForNextLevel: levelStepCost(level),
  );
}

/// Current one-based level for [totalXp].
int levelFromXp(int totalXp) => xpProgressFor(totalXp).level;

/// XP still required to reach the next level from [level].
int xpToNextLevel(int level) => levelStepCost(level);
