/// Local-calendar streak rules and the freeze assumption from product.md.
///
/// Pure Dart: time is injected through [Clock] so tests can cross midnight.
library;

import 'dart:math' as math;

/// Maximum number of freezes a player can hold.
const int maxStreakFreezes = 2;

/// One freeze is earned every time the streak reaches a multiple of this.
const int streakFreezeInterval = 7;

/// Injectable time source.
abstract interface class Clock {
  DateTime now();
}

/// Real device clock.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Truncates [value] to the start of the device-local calendar day.
DateTime localDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Whole local calendar days between two instants.
int daysBetween(DateTime from, DateTime to) =>
    localDay(to).difference(localDay(from)).inDays;

/// Persisted streak values. `lastReviewDate` is a local calendar day.
class StreakState {
  const StreakState({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastReviewDate,
    this.freezes = 0,
  });

  final int currentStreak;
  final int bestStreak;
  final DateTime? lastReviewDate;
  final int freezes;

  StreakState copyWith({
    int? currentStreak,
    int? bestStreak,
    DateTime? lastReviewDate,
    bool clearLastReviewDate = false,
    int? freezes,
  }) {
    return StreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastReviewDate: clearLastReviewDate
          ? null
          : lastReviewDate ?? this.lastReviewDate,
      freezes: freezes ?? this.freezes,
    );
  }
}

/// Something that happened to the streak and deserves a pop-up.
sealed class StreakEvent {
  const StreakEvent();
}

/// The streak survived and grew to [days].
class StreakContinued extends StreakEvent {
  const StreakContinued(this.days);

  final int days;
}

/// A freeze covered exactly one missed day.
class FreezeUsed extends StreakEvent {
  const FreezeUsed({required this.streakDays, required this.freezesLeft});

  /// Streak length that was saved.
  final int streakDays;

  /// Freezes still in the inventory.
  final int freezesLeft;
}

/// The streak ended. [previousDays] is the length it had before the gap.
class StreakLost extends StreakEvent {
  const StreakLost(this.previousDays);

  final int previousDays;
}

/// Result of a streak calculation.
class StreakTransition {
  const StreakTransition(this.state, {this.events = const []});

  final StreakState state;
  final List<StreakEvent> events;
}

/// Handles a missed day before the player studies again.
///
/// - Gap of 0 or 1 day: nothing to do.
/// - Exactly one missed day and a freeze available: consume one freeze and
///   mark the missed day as covered so the next review continues the streak.
/// - Anything else: the streak is lost.
StreakTransition resolvePendingStreak(StreakState state, DateTime now) {
  final last = state.lastReviewDate;
  if (last == null) return StreakTransition(state);

  final gap = daysBetween(last, now);
  if (gap <= 1) return StreakTransition(state);

  if (gap == 2 && state.freezes > 0) {
    final freezesLeft = state.freezes - 1;
    return StreakTransition(
      state.copyWith(
        freezes: freezesLeft,
        lastReviewDate: localDay(now).subtract(const Duration(days: 1)),
      ),
      events: [
        FreezeUsed(streakDays: state.currentStreak, freezesLeft: freezesLeft),
      ],
    );
  }

  // Already reset (for example the event was shown earlier today).
  if (state.currentStreak == 0) {
    return StreakTransition(state.copyWith(lastReviewDate: localDay(now)));
  }

  return StreakTransition(
    state.copyWith(
      currentStreak: 0,
      bestStreak: math.max(state.bestStreak, state.currentStreak),
      lastReviewDate: localDay(now),
    ),
    events: [StreakLost(state.currentStreak)],
  );
}

/// Registers one review day and grants freezes on every 7th day.
///
/// Call [resolvePendingStreak] first when a day may have been missed.
StreakTransition registerReviewDay(StreakState state, DateTime now) {
  final today = localDay(now);
  final last = state.lastReviewDate;

  if (last != null) {
    final gap = daysBetween(last, now);
    if (gap == 0 && state.currentStreak > 0) {
      return StreakTransition(state);
    }
  }

  final previous = state.currentStreak;
  final gap = last == null ? null : daysBetween(last, now);
  final current = gap == 1 ? previous + 1 : 1;

  var freezes = state.freezes;
  if (current % streakFreezeInterval == 0 && freezes < maxStreakFreezes) {
    freezes++;
  }

  return StreakTransition(
    state.copyWith(
      currentStreak: current,
      bestStreak: math.max(state.bestStreak, current),
      lastReviewDate: today,
      freezes: freezes,
    ),
    events: [StreakContinued(current)],
  );
}

/// Resolves a possibly missed day and then registers today's review.
///
/// The returned events are ordered: a freeze (or loss) first, then the
/// continued streak when the review actually advances it.
StreakTransition recordReviewDay(StreakState state, DateTime now) {
  final pending = resolvePendingStreak(state, now);
  final registered = registerReviewDay(pending.state, now);
  return StreakTransition(
    registered.state,
    events: [...pending.events, ...registered.events],
  );
}
