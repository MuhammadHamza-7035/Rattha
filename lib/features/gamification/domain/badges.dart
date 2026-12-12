/// Badge families, their tier thresholds, and the evaluation rules.
///
/// Exactly one const table ([badgeFamilies]) defines every family. Tiers run
/// Bronze → Diamond. Badges are cosmetic only.
library;

/// Tier order is significant: a higher index is a higher tier.
enum BadgeTier { bronze, silver, gold, platinum, diamond }

/// All badge families in the v1 build.
///
/// Five come from product.md (streak, decks, goals, night owl, cards). The
/// remaining three are [xpEarned], [daysStudied] and [earlyBird].
enum BadgeFamily {
  streak,
  decksCreated,
  goalsHit,
  nightOwl,
  cardsReviewed,
  xpEarned,
  daysStudied,
  earlyBird,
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
/// Thresholds are deliberately chosen so a normal first session (one deck, one
/// card, one review) does not unlock a badge immediately.
const List<BadgeFamilySpec> badgeFamilies = [
  BadgeFamilySpec(
    family: BadgeFamily.streak,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 3),
      BadgeTierSpec(BadgeTier.silver, 7),
      BadgeTierSpec(BadgeTier.gold, 14),
      BadgeTierSpec(BadgeTier.platinum, 30),
      BadgeTierSpec(BadgeTier.diamond, 60),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.decksCreated,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 2),
      BadgeTierSpec(BadgeTier.silver, 5),
      BadgeTierSpec(BadgeTier.gold, 10),
      BadgeTierSpec(BadgeTier.platinum, 25),
      BadgeTierSpec(BadgeTier.diamond, 50),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.goalsHit,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 1),
      BadgeTierSpec(BadgeTier.silver, 7),
      BadgeTierSpec(BadgeTier.gold, 30),
      BadgeTierSpec(BadgeTier.platinum, 100),
      BadgeTierSpec(BadgeTier.diamond, 365),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.nightOwl,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 5),
      BadgeTierSpec(BadgeTier.silver, 15),
      BadgeTierSpec(BadgeTier.gold, 50),
      BadgeTierSpec(BadgeTier.platinum, 120),
      BadgeTierSpec(BadgeTier.diamond, 300),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.cardsReviewed,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 10),
      BadgeTierSpec(BadgeTier.silver, 100),
      BadgeTierSpec(BadgeTier.gold, 500),
      BadgeTierSpec(BadgeTier.platinum, 2000),
      BadgeTierSpec(BadgeTier.diamond, 5000),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.xpEarned,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 500),
      BadgeTierSpec(BadgeTier.silver, 2000),
      BadgeTierSpec(BadgeTier.gold, 5000),
      BadgeTierSpec(BadgeTier.platinum, 15000),
      BadgeTierSpec(BadgeTier.diamond, 50000),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.daysStudied,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 2),
      BadgeTierSpec(BadgeTier.silver, 7),
      BadgeTierSpec(BadgeTier.gold, 14),
      BadgeTierSpec(BadgeTier.platinum, 30),
      BadgeTierSpec(BadgeTier.diamond, 100),
    ],
  ),
  BadgeFamilySpec(
    family: BadgeFamily.earlyBird,
    tiers: [
      BadgeTierSpec(BadgeTier.bronze, 5),
      BadgeTierSpec(BadgeTier.silver, 20),
      BadgeTierSpec(BadgeTier.gold, 50),
      BadgeTierSpec(BadgeTier.platinum, 120),
      BadgeTierSpec(BadgeTier.diamond, 300),
    ],
  ),
];

/// Snapshot of every counter the badge table uses.
class BadgeStats {
  const BadgeStats({
    this.streakDays = 0,
    this.decksCreated = 0,
    this.goalsHit = 0,
    this.nightOwlReviews = 0,
    this.cardsReviewed = 0,
    this.totalXp = 0,
    this.daysStudied = 0,
    this.earlyBirdReviews = 0,
  });

  final int streakDays;
  final int decksCreated;
  final int goalsHit;

  /// Reviews between 22:00 and 03:59 local time.
  final int nightOwlReviews;

  final int cardsReviewed;
  final int totalXp;

  /// Distinct local calendar days with at least one review.
  final int daysStudied;

  /// Reviews between 04:00 and 05:59 local time.
  final int earlyBirdReviews;

  int valueFor(BadgeFamily family) => switch (family) {
    BadgeFamily.streak => streakDays,
    BadgeFamily.decksCreated => decksCreated,
    BadgeFamily.goalsHit => goalsHit,
    BadgeFamily.nightOwl => nightOwlReviews,
    BadgeFamily.cardsReviewed => cardsReviewed,
    BadgeFamily.xpEarned => totalXp,
    BadgeFamily.daysStudied => daysStudied,
    BadgeFamily.earlyBird => earlyBirdReviews,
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
    final value = stats.valueFor(family.family);
    BadgeTier? reached;
    for (final tier in family.tiers) {
      if (value >= tier.threshold) reached = tier.tier;
    }
    if (reached == null) continue;
    final current = earned[family.family];
    if (current == null || reached.index > current.index) {
      awards.add(BadgeAward(family: family.family, tier: reached));
    }
  }
  return List.unmodifiable(awards);
}
