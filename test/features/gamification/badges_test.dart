import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/gamification/domain/badges.dart';

void main() {
  test('the const table has one ascending tier list per v2 family', () {
    expect(badgeFamilies, hasLength(BadgeFamily.values.length));
    expect(BadgeFamily.values, hasLength(11));
    expect(
      BadgeFamily.values.map((family) => family.name),
      isNot(contains('decksCreated')),
    );
    expect(
      BadgeFamily.values.map((family) => family.name),
      isNot(contains('xpEarned')),
    );
    expect(
      BadgeFamily.values.map((family) => family.name),
      isNot(contains('daysStudied')),
    );
    for (final family in badgeFamilies) {
      expect(family.tiers, hasLength(BadgeTier.values.length));
      for (var index = 1; index < family.tiers.length; index++) {
        expect(
          family.tiers[index].threshold,
          greaterThan(family.tiers[index - 1].threshold),
          reason: family.family.name,
        );
        expect(family.tiers[index].tier, BadgeTier.values[index]);
      }
    }
  });

  test('thresholds mirror docs/badges.md', () {
    List<int> thresholds(BadgeFamily family) => [
      for (final tier in badgeFamilySpec(family).tiers) tier.threshold,
    ];

    expect(thresholds(BadgeFamily.streak), [7, 30, 100, 250, 500]);
    expect(thresholds(BadgeFamily.cardsReviewed), [
      500,
      2500,
      10000,
      25000,
      50000,
    ]);
    expect(thresholds(BadgeFamily.cardsMastered), [50, 250, 1000, 3000, 7500]);
    expect(thresholds(BadgeFamily.goalsHit), [10, 50, 150, 365, 700]);
    expect(thresholds(BadgeFamily.nightOwl), [5, 25, 75, 150, 300]);
    expect(thresholds(BadgeFamily.earlyBird), [5, 25, 75, 150, 300]);
    expect(thresholds(BadgeFamily.decksStudied), [2, 5, 10, 20, 40]);
    expect(thresholds(BadgeFamily.timeInvested), [5, 25, 100, 300, 750]);
    expect(thresholds(BadgeFamily.perfectSessions), [5, 25, 100, 250, 500]);
    expect(thresholds(BadgeFamily.marathon), [3, 15, 50, 120, 250]);
    expect(thresholds(BadgeFamily.retention), [80, 85, 90, 92, 95]);
  });

  test('499 vs 500 reviews boundary awards nothing then Bronze', () {
    final below = evaluateBadges(const BadgeStats(cardsReviewed: 499))
        .where((award) => award.family == BadgeFamily.cardsReviewed);
    expect(below, isEmpty);

    final bronze = evaluateBadges(const BadgeStats(cardsReviewed: 500))
        .where((award) => award.family == BadgeFamily.cardsReviewed)
        .single;
    expect(bronze.tier, BadgeTier.bronze);

    final silver = evaluateBadges(const BadgeStats(cardsReviewed: 2500))
        .where((award) => award.family == BadgeFamily.cardsReviewed)
        .single;
    expect(silver.tier, BadgeTier.silver);
  });

  test('already earned tiers are not returned again', () {
    final awards = evaluateBadges(
      const BadgeStats(cardsReviewed: 2500),
      earned: {BadgeFamily.cardsReviewed: BadgeTier.silver},
    );
    expect(
      awards.where((award) => award.family == BadgeFamily.cardsReviewed),
      isEmpty,
    );
  });

  test('a jump across tiers returns only the highest new tier', () {
    final award = evaluateBadges(const BadgeStats(cardsReviewed: 50000))
        .where((item) => item.family == BadgeFamily.cardsReviewed)
        .single;
    expect(award.tier, BadgeTier.diamond);
  });

  test('every family uses its new metric', () {
    final awards = evaluateBadges(
      const BadgeStats(
        streakDays: 7,
        cardsReviewed: 500,
        cardsMastered: 50,
        goalsHit: 10,
        nightOwlDays: 5,
        earlyBirdDays: 5,
        decksStudied: 2,
        studyHours: 5,
        perfectSessions: 5,
        marathonSessions: 3,
        retentionPercent: 80,
      ),
    );
    final byFamily = {for (final award in awards) award.family: award.tier};
    expect(byFamily, hasLength(BadgeFamily.values.length));
    for (final family in BadgeFamily.values) {
      expect(byFamily[family], BadgeTier.bronze, reason: family.name);
    }
  });
}
