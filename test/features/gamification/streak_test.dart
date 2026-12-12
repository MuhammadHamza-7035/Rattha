import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/gamification/domain/streak.dart';

void main() {
  DateTime day(
    int year,
    int month,
    int date, [
    int hour = 12,
    int minute = 0,
  ]) => DateTime(year, month, date, hour, minute);

  test('a review on the next calendar day extends the streak', () {
    final first = recordReviewDay(
      const StreakState(),
      day(2026, 12, 10, 23, 59),
    );
    expect(first.state.currentStreak, 1);

    final second = recordReviewDay(first.state, day(2026, 12, 11, 0, 1));
    expect(second.state.currentStreak, 2);
    expect(second.events.whereType<StreakContinued>().single.days, 2);
  });

  test('multiple reviews on the same day do not grow the streak', () {
    final first = recordReviewDay(const StreakState(), day(2026, 12, 10));
    final second = recordReviewDay(first.state, day(2026, 12, 10, 20));
    expect(second.state.currentStreak, 1);
    expect(second.events, isEmpty);
  });

  test('one missed day consumes exactly one freeze', () {
    final state = StreakState(
      currentStreak: 14,
      bestStreak: 14,
      lastReviewDate: day(2026, 12, 10),
      freezes: 2,
    );

    final resolved = resolvePendingStreak(state, day(2026, 12, 12));
    final event = resolved.events.whereType<FreezeUsed>().single;
    expect(event.streakDays, 14);
    expect(event.freezesLeft, 1);
    expect(resolved.state.freezes, 1);
    expect(resolved.state.currentStreak, 14);
    expect(resolved.state.lastReviewDate, DateTime(2026, 12, 11));

    // Resolving again on the same day must not consume another freeze.
    final again = resolvePendingStreak(resolved.state, day(2026, 12, 12, 18));
    expect(again.events, isEmpty);
    expect(again.state.freezes, 1);
    expect(again.state.lastReviewDate, DateTime(2026, 12, 11));

    // The review on the saved day continues the streak.
    final reviewed = recordReviewDay(resolved.state, day(2026, 12, 12));
    expect(reviewed.state.currentStreak, 15);
  });

  test('two missed days lose the streak even with freezes', () {
    final state = StreakState(
      currentStreak: 14,
      bestStreak: 14,
      lastReviewDate: day(2026, 12, 10),
      freezes: 2,
    );

    final resolved = resolvePendingStreak(state, day(2026, 12, 13));
    final event = resolved.events.whereType<StreakLost>().single;
    expect(event.previousDays, 14);
    expect(resolved.state.currentStreak, 0);
    expect(resolved.state.bestStreak, 14);
    expect(resolved.state.freezes, 2);

    // The next review starts a new one-day streak.
    final reviewed = recordReviewDay(resolved.state, day(2026, 12, 13));
    expect(reviewed.state.currentStreak, 1);
  });

  test('freezes are earned every seven days and capped at two', () {
    var state = const StreakState();
    var now = day(2026, 1, 1);

    for (var index = 0; index < 7; index++) {
      state = recordReviewDay(state, now).state;
      now = now.add(const Duration(days: 1));
    }
    expect(state.currentStreak, 7);
    expect(state.freezes, 1);

    for (var index = 0; index < 7; index++) {
      state = recordReviewDay(state, now).state;
      now = now.add(const Duration(days: 1));
    }
    expect(state.currentStreak, 14);
    expect(state.freezes, 2);

    for (var index = 0; index < 7; index++) {
      state = recordReviewDay(state, now).state;
      now = now.add(const Duration(days: 1));
    }
    expect(state.currentStreak, 21);
    expect(state.freezes, maxStreakFreezes);
  });
}
