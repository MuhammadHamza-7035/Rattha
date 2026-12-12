import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/profile/domain/profile_stats.dart';

void main() {
  group('CalculateRetentionRate', () {
    test(
      'counts Good and Easy only for review-state answers in last 30 days',
      () {
        final now = DateTime(2026, 12, 12, 12);
        final reviews = [
          ProfileReviewEntry(
            reviewedAt: DateTime(2026, 12, 12, 9),
            rating: 2,
            previousState: 'review',
          ),
          ProfileReviewEntry(
            reviewedAt: DateTime(2026, 12, 11, 9),
            rating: 3,
            previousState: 'review',
          ),
          ProfileReviewEntry(
            reviewedAt: DateTime(2026, 12, 10, 9),
            rating: 1,
            previousState: 'review',
          ),
          ProfileReviewEntry(
            reviewedAt: DateTime(2026, 12, 9, 9),
            rating: 2,
            previousState: 'learning',
          ),
          ProfileReviewEntry(
            reviewedAt: DateTime(2026, 11, 12, 9),
            rating: 3,
            previousState: 'review',
          ),
        ];

        expect(
          const CalculateRetentionRate()(reviews, now: now),
          closeTo(2 / 3, 0.0001),
        );
      },
    );

    test('returns zero when there are no eligible answers', () {
      expect(
        const CalculateRetentionRate()(const [], now: DateTime(2026, 12, 12)),
        0,
      );
    });
  });

  test('maturity breakdown uses the 21-day stability boundary', () {
    final result = const BreakDownCardMaturity().call(const [
      ProfileCardEntry(state: 'new', stability: null),
      ProfileCardEntry(state: 'learning', stability: 80),
      ProfileCardEntry(state: 'relearning', stability: 50),
      ProfileCardEntry(state: 'review', stability: 20.99),
      ProfileCardEntry(state: 'review', stability: 21),
    ]);

    expect(result.newCards, 1);
    expect(result.learning, 2);
    expect(result.young, 1);
    expect(result.mature, 1);
    expect(result.total, 5);
  });

  test('streak calendar includes zero days and aggregates by local day', () {
    final now = DateTime(2026, 12, 12, 15);
    final days = const BuildStreakCalendar()(
      [
        ProfileReviewEntry(
          reviewedAt: DateTime(2026, 12, 10, 9),
          rating: 2,
          previousState: 'review',
        ),
        ProfileReviewEntry(
          reviewedAt: DateTime(2026, 12, 10, 19),
          rating: 3,
          previousState: 'review',
        ),
        ProfileReviewEntry(
          reviewedAt: DateTime(2026, 12, 12, 9),
          rating: 2,
          previousState: 'review',
        ),
      ],
      now: now,
      days: 4,
    );

    expect(days.map((day) => day.day), [
      DateTime(2026, 12, 9),
      DateTime(2026, 12, 10),
      DateTime(2026, 12, 11),
      DateTime(2026, 12, 12),
    ]);
    expect(days.map((day) => day.reviews), [0, 2, 0, 1]);
  });

  test('showcase selection toggles off and never exceeds three badges', () {
    var selected = const <String>[];
    for (final id in ['streak:bronze', 'xpEarned:silver', 'daysStudied:gold']) {
      selected = toggleShowcaseBadge(selected, id);
    }

    selected = toggleShowcaseBadge(selected, 'earlyBird:bronze');
    expect(selected, ['streak:bronze', 'xpEarned:silver', 'daysStudied:gold']);

    selected = toggleShowcaseBadge(selected, 'xpEarned:silver');
    expect(selected, ['streak:bronze', 'daysStudied:gold']);
    selected = toggleShowcaseBadge(selected, 'earlyBird:bronze');
    expect(selected, ['streak:bronze', 'daysStudied:gold', 'earlyBird:bronze']);
  });
}
