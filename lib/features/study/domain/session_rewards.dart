/// Rewards earned by one study session.
///
/// Pure Dart and independent of the gamification domain, so the study feature
/// can carry its own summary model into the summary screen.
class SessionRewards {
  const SessionRewards({
    this.xp = 0,
    this.streakDays,
    this.levelFrom,
    this.levelTo,
    this.newBadges = const [],
    this.freezeUsed = false,
    this.streakLostFrom,
    this.goalHit = false,
  });

  /// XP earned by this session, including session and goal bonuses.
  final int xp;

  /// Streak length after the session, or `null` when unknown.
  final int? streakDays;

  /// Previous and new level when the session caused at least one level-up.
  final int? levelFrom;
  final int? levelTo;

  /// Badge families and tiers unlocked by this session.
  final List<SessionBadgeReward> newBadges;

  /// A freeze covered a missed day.
  final bool freezeUsed;

  /// Length of the streak that ended, or `null` when it survived.
  final int? streakLostFrom;

  /// The daily goal was reached during this session.
  final bool goalHit;

  bool get hasXp => xp > 0;
  bool get hasStreak => streakDays != null && streakDays! > 0;
  bool get hasLevelUp => levelFrom != null && levelTo != null;
  bool get hasBadges => newBadges.isNotEmpty;
  bool get hasFreezeUsed => freezeUsed;
  bool get hasStreakLost => streakLostFrom != null;

  bool get hasAny =>
      hasXp ||
      hasStreak ||
      hasLevelUp ||
      hasBadges ||
      hasFreezeUsed ||
      hasStreakLost ||
      goalHit;

  static const empty = SessionRewards();
}

/// One badge unlocked in a session.
class SessionBadgeReward {
  const SessionBadgeReward({required this.familyId, required this.tierId});

  final String familyId;
  final String tierId;
}
