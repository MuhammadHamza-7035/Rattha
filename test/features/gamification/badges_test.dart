import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/gamification/domain/badges.dart';

void main() {
  test('the const table has one ascending tier list per family', () {
    expect(badgeFamilies, hasLength(BadgeFamily.values.length));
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

  test('thresholds award exactly the expected tier', () {
    final below = evaluateBadges(const BadgeStats(cardsReviewed: 9))
        .where((award) => award.family == BadgeFamily.cardsReviewed);
    expect(below, isEmpty);

    final silver = evaluateBadges(const BadgeStats(cardsReviewed: 100))
        .where((award) => award.family == BadgeFamily.cardsReviewed)
        .single;
    expect(silver.tier, BadgeTier.silver);

    final gold = evaluateBadges(const BadgeStats(cardsReviewed: 500))
        .where((award) => award.family == BadgeFamily.cardsReviewed)
        .single;
    expect(gold.tier, BadgeTier.gold);
  });

  test('already earned tiers are not returned again', () {
    final awards = evaluateBadges(
      const BadgeStats(cardsReviewed: 100),
      earned: {BadgeFamily.cardsReviewed: BadgeTier.silver},
    );
    expect(
      awards.where((award) => award.family == BadgeFamily.cardsReviewed),
      isEmpty,
    );
  });

  test('a jump across tiers returns only the highest new tier', () {
    final award = evaluateBadges(const BadgeStats(cardsReviewed: 5000))
        .where((item) => item.family == BadgeFamily.cardsReviewed)
        .single;
    expect(award.tier, BadgeTier.diamond);
  });

  test('streak, decks, goals and time-of-day families use their counters', () {
    final awards = evaluateBadges(
      const BadgeStats(
        streakDays: 14,
        decksCreated: 2,
        goalsHit: 1,
        nightOwlReviews: 5,
        daysStudied: 2,
        earlyBirdReviews: 5,
      ),
    );
    final byFamily = {for (final award in awards) award.family: award.tier};
    expect(byFamily[BadgeFamily.streak], BadgeTier.gold);
    expect(byFamily[BadgeFamily.decksCreated], BadgeTier.bronze);
    expect(byFamily[BadgeFamily.goalsHit], BadgeTier.bronze);
    expect(byFamily[BadgeFamily.nightOwl], BadgeTier.bronze);
    expect(byFamily[BadgeFamily.daysStudied], BadgeTier.bronze);
    expect(byFamily[BadgeFamily.earlyBird], BadgeTier.bronze);
  });
}
