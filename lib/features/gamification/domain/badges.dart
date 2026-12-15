/// Badge families, their tier thresholds, and the evaluation rules.
///
/// Exactly one const table ([badgeFamilies]) defines every family. Tiers run
/// Bronze → Diamond. Badges are cosmetic only.
library;

/// Version of the badge threshold table stored in shared_preferences.
const int badgesTableVersion = 2;

/// Tier order is significant: a higher index is a higher tier.
enum BadgeTier { bronze, silver, gold, platinum, diamond }

/// All badge families in the v2 table (`docs/badges.md`).
enum BadgeFamily {
  streak,
  cardsReviewed,
  cardsMastered,
  goalsHit,
  nightOwl,
  earlyBird,
  decksStudied,
  timeInvested,
  perfectSessions,
  marathon,
  retention,
}

/// One tier threshold for a family.
class BadgeTierSpec {
  const BadgeTierSpec(this.tier, this.threshold);

  final BadgeTier tier;
  final int threshold;
}

/// A badge family and its ascending tier thresholds.
class BadgeFamilySpec {
  const BadgeFamilySpec({required this.family, required this.tiers});

  final BadgeFamily family;
  final List<BadgeTierSpec> tiers;
}

/// The single source of truth for badge thresholds.
///
/// Mirrors `docs/badges.md` exactly. Badges reward effort over time, never
/// bulk actions; creation-count families are intentionally absent.
const List<BadgeFamilySpec> badgeFamilies = [
  BadgeFamilySpec(
    family: BadgeFamily.streak,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 7),
      BadgeTierSpec(BadgeTier.silver, 30),
      BadgeTierSpec(BadgeTier.gold, 100),
      BadgeTierSpec(BadgeTier.platinum, 250),
      BadgeTierSpec(BadgeTier.diamond, 500),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.cardsReviewed,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 500),
      BadgeTierSpec(BadgeTier.silver, 2500),
      BadgeTierSpec(BadgeTier.gold, 10000),
      BadgeTierSpec(BadgeTier.platinum, 25000),
      BadgeTierSpec(BadgeTier.diamond, 50000),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.cardsMastered,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 50),
      BadgeTierSpec(BadgeTier.silver, 250),
      BadgeTierSpec(BadgeTier.gold, 1000),
      BadgeTierSpec(BadgeTier.platinum, 3000),
      BadgeTierSpec(BadgeTier.diamond, 7500),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.goalsHit,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 10),
      BadgeTierSpec(BadgeTier.silver, 50),
      BadgeTierSpec(BadgeTier.gold, 150),
      BadgeTierSpec(BadgeTier.platinum, 365),
      BadgeTierSpec(BadgeTier.diamond, 700),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.nightOwl,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 5),
      BadgeTierSpec(BadgeTier.silver, 25),
      BadgeTierSpec(BadgeTier.gold, 75),
      BadgeTierSpec(BadgeTier.platinum, 150),
      BadgeTierSpec(BadgeTier.diamond, 300),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.earlyBird,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 5),
      BadgeTierSpec(BadgeTier.silver, 25),
      BadgeTierSpec(BadgeTier.gold, 75),
      BadgeTierSpec(BadgeTier.platinum, 150),
      BadgeTierSpec(BadgeTier.diamond, 300),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.decksStudied,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 2),
      BadgeTierSpec(BadgeTier.silver, 5),
      BadgeTierSpec(BadgeTier.gold, 10),
      BadgeTierSpec(BadgeTier.platinum, 20),
      BadgeTierSpec(BadgeTier.diamond, 40),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.timeInvested,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 5),
      BadgeTierSpec(BadgeTier.silver, 25),
      BadgeTierSpec(BadgeTier.gold, 100),
      BadgeTierSpec(BadgeTier.platinum, 300),
      BadgeTierSpec(BadgeTier.diamond, 750),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.perfectSessions,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 5),
      BadgeTierSpec(BadgeTier.silver, 25),
      BadgeTierSpec(BadgeTier.gold, 100),
      BadgeTierSpec(BadgeTier.platinum, 250),
      BadgeTierSpec(BadgeTier.diamond, 500),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.marathon,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 3),
      BadgeTierSpec(BadgeTier.silver, 15),
      BadgeTierSpec(BadgeTier.gold, 50),
      BadgeTierSpec(BadgeTier.platinum, 120),
      BadgeTierSpec(BadgeTier.diamond, 250),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.retention,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 80),
      BadgeTierSpec(BadgeTier.silver, 85),
      BadgeTierSpec(BadgeTier.gold, 90),
      BadgeTierSpec(BadgeTier.platinum, 92),
      BadgeTierSpec(BadgeTier.diamond, 95),
    ],
  ),
];

/// Returns the spec for [family] from the single const table.
BadgeFamilySpec badgeFamilySpec(BadgeFamily family) {
  for (final spec in badgeFamilies) {
    if (spec.family == family) return spec;
  }
  throw StateError('Missing badge family spec: ${family.name}');
}

/// Highest tier reached by [value] in [family], or null when below Bronze.
BadgeTier? highestTierReached(BadgeFamily family, int value) {
  BadgeTier? reached;
  for (final tier in badgeFamilySpec(family).tiers) {
    if (value >= tier.threshold) reached = tier.tier;
  }
  return reached;
}

/// Threshold for [tier] in [family], or null when the tier is unknown.
int? thresholdFor(BadgeFamily family, BadgeTier tier) {
  for (final item in badgeFamilySpec(family).tiers) {
    if (item.tier == tier) return item.threshold;
  }
  return null;
}

/// Snapshot of every metric the v2 badge table uses.
class BadgeStats {
  const BadgeStats({
    this.streakDays = 0,
    this.cardsReviewed = 0,
    this.cardsMastered = 0,
    this.goalsHit = 0,
    this.nightOwlDays = 0,
    this.earlyBirdDays = 0,
    this.decksStudied = 0,
    this.studyHours = 0,
    this.perfectSessions = 0,
    this.marathonSessions = 0,
    this.retentionPercent = 0,
  });

  /// Best consecutive streak days, including freeze-covered days.
  final int streakDays;
  final int cardsReviewed;
  final int cardsMastered;
  final int goalsHit;
  final int nightOwlDays;
  final int earlyBirdDays;
  final int decksStudied;
  final int studyHours;
  final int perfectSessions;
  final int marathonSessions;

  /// 30-day retention percentage, or 0 below the minimum review volume.
  final int retentionPercent;

  int valueFor(BadgeFamily family) => switch (family) {
    BadgeFamily.streak => streakDays,
    BadgeFamily.cardsReviewed => cardsReviewed,
    BadgeFamily.cardsMastered => cardsMastered,
    BadgeFamily.goalsHit => goalsHit,
    BadgeFamily.nightOwl => nightOwlDays,
    BadgeFamily.earlyBird => earlyBirdDays,
    BadgeFamily.decksStudied => decksStudied,
    BadgeFamily.timeInvested => studyHours,
    BadgeFamily.perfectSessions => perfectSessions,
    BadgeFamily.marathon => marathonSessions,
    BadgeFamily.retention => retentionPercent,
  };
}

/// A newly earned badge family + tier.
class BadgeAward {
  const BadgeAward({required this.family, required this.tier});

  final BadgeFamily family;
  final BadgeTier tier;
}

/// Returns one award per family whose highest reached tier is above the tier
/// already stored in [earned].
///
/// Only the highest new tier is returned so a player who jumps several tiers
/// gets one pop-up per family instead of one per threshold.
List<BadgeAward> evaluateBadges(
  BadgeStats stats, {
  Map<BadgeFamily, BadgeTier> earned = const {},
}) {
  final awards = <BadgeAward>[];
  for (final family in badgeFamilies) {
    final reached = highestTierReached(
      family.family,
      stats.valueFor(family.family),
    );
    if (reached == null) continue;
    final current = earned[family.family];
    if (current == null || reached.index > current.index) {
      awards.add(BadgeAward(family: family.family, tier: reached));
    }
  }
  return List.unmodifiable(awards);
}
