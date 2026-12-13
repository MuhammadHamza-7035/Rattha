import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';

void main() {
  group('LeaderboardPeriod.keyFor', () {
    test('daily uses the local calendar date with padding', () {
      expect(
        LeaderboardPeriod.daily.keyFor(DateTime(2026, 1, 5, 23, 59)),
        '2026-01-05',
      );
      expect(
        LeaderboardPeriod.daily.keyFor(DateTime(2026, 12, 10, 0, 1)),
        '2026-12-10',
      );
    });

    test('monthly changes on the first day of the next month', () {
      final january = DateTime(2026, 1, 31, 23, 59);
      final february = DateTime(2026, 2, 1, 0, 1);

      expect(LeaderboardPeriod.monthly.keyFor(january), '2026-01');
      expect(LeaderboardPeriod.monthly.keyFor(february), '2026-02');
      expect(LeaderboardPeriod.daily.keyFor(february), '2026-02-01');
    });

    test('all-time is always "all"', () {
      expect(LeaderboardPeriod.allTime.keyFor(DateTime(1999, 1, 1)), 'all');
      expect(LeaderboardPeriod.allTime.keyFor(DateTime(2030, 6, 6)), 'all');
    });
  });

  group('ISO week keys', () {
    test('Monday and Sunday of the same week share the key', () {
      expect(isoWeekKey(DateTime(2026, 1, 5)), '2026-W02'); // Monday
      expect(isoWeekKey(DateTime(2026, 1, 11)), '2026-W02'); // Sunday
    });

    test('the next Monday starts a new week', () {
      expect(isoWeekKey(DateTime(2026, 1, 12)), '2026-W03');
    });

    test('days before the first Thursday belong to W01', () {
      expect(isoWeekKey(DateTime(2025, 12, 29)), '2026-W01'); // Monday
      expect(isoWeekKey(DateTime(2025, 12, 31)), '2026-W01');
      expect(isoWeekKey(DateTime(2026, 1, 1)), '2026-W01'); // Thursday
      expect(isoWeekKey(DateTime(2026, 1, 4)), '2026-W01'); // Sunday
    });

    test('year boundary follows the Thursday rule', () {
      expect(isoWeekKey(DateTime(2024, 12, 30)), '2025-W01');
      expect(isoWeekKey(DateTime(2025, 1, 1)), '2025-W01');
      expect(isoWeekKey(DateTime(2025, 1, 6)), '2025-W02');
    });

    test('week numbers are zero-padded', () {
      expect(isoWeekKey(DateTime(2026, 12, 10)), '2026-W50');
      expect(isoWeekKey(DateTime(2026, 3, 2)), '2026-W10');
    });
  });

  test('document ids combine wire name and period key', () {
    final date = DateTime(2026, 12, 10);

    expect(LeaderboardPeriod.daily.documentId(date), 'daily_2026-12-10');
    expect(LeaderboardPeriod.weekly.documentId(date), 'weekly_2026-W50');
    expect(LeaderboardPeriod.monthly.documentId(date), 'monthly_2026-12');
    expect(LeaderboardPeriod.allTime.documentId(date), 'alltime_all');
  });

  test('RankBy maps to the Firestore field names', () {
    expect(RankBy.xp.fieldName, 'xp');
    expect(RankBy.cards.fieldName, 'cards');
    expect(RankBy.streak.fieldName, 'streak');
    expect(RankBy.time.fieldName, 'timeSecs');
  });

  test('LeaderboardEntry.valueFor picks the ranked metric', () {
    final entry = LeaderboardEntry(
      uid: 'u1',
      username: 'moeen',
      avatarId: 'owl',
      xp: 1200,
      cards: 40,
      streak: 12,
      timeSecs: 3600,
      updatedAt: DateTime(2026, 12, 10),
    );

    expect(entry.valueFor(RankBy.xp), 1200);
    expect(entry.valueFor(RankBy.cards), 40);
    expect(entry.valueFor(RankBy.streak), 12);
    expect(entry.valueFor(RankBy.time), 3600);
  });
}
