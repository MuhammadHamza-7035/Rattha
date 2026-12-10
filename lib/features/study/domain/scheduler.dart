import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:rattha/features/decks/domain/deck_domain.dart' as deck_domain;
import 'package:rattha/features/study/domain/study_repository.dart';

class ScheduleParams {
  const ScheduleParams({
    this.desiredRetention = 0.9,
    this.learningSteps = const [Duration(minutes: 1), Duration(minutes: 10)],
  });

  final double desiredRetention;
  final List<Duration> learningSteps;
}

class SchedulePreview {
  const SchedulePreview(this.intervals);

  final Map<Rating, Duration> intervals;

  Duration operator [](Rating rating) => intervals[rating]!;
}

class ScheduleResult {
  const ScheduleResult({required this.card, required this.interval});

  final deck_domain.Card card;
  final Duration interval;
}

abstract interface class Scheduler {
  SchedulePreview preview(
    deck_domain.Card card,
    DateTime now,
    ScheduleParams params,
  );

  ScheduleResult apply(
    deck_domain.Card card,
    Rating rating,
    DateTime now,
    ScheduleParams params,
  );
}

/// Adapter for fsrs 2.0.1 using its default FSRS-5 parameters.
/// Fuzzing is disabled so previews are stable and match the applied interval.
class FsrsScheduler implements Scheduler {
  const FsrsScheduler();

  @override
  SchedulePreview preview(
    deck_domain.Card card,
    DateTime now,
    ScheduleParams params,
  ) {
    return SchedulePreview({
      for (final rating in Rating.values)
        rating: apply(card, rating, now, params).interval,
    });
  }

  @override
  ScheduleResult apply(
    deck_domain.Card card,
    Rating rating,
    DateTime now,
    ScheduleParams params,
  ) {
    final learningSteps = List<Duration>.unmodifiable(params.learningSteps);
    final scheduler = fsrs.Scheduler(
      desiredRetention: params.desiredRetention,
      learningSteps: learningSteps,
      relearningSteps: learningSteps,
      enableFuzzing: false,
    );
    final fsrsCard = fsrs.Card(
      cardId: card.id.hashCode,
      state: switch (card.state) {
        'review' => fsrs.State.review,
        'relearning' => fsrs.State.relearning,
        _ => fsrs.State.learning,
      },
      step: card.state == 'new' ? 0 : card.learningStep,
      stability: card.stability,
      difficulty: card.difficulty,
      due: card.due.toUtc(),
      lastReview: card.lastReview?.toUtc(),
    );
    final applied = scheduler.reviewCard(
      fsrsCard,
      fsrs.Rating.fromValue(rating.index + 1),
      reviewDateTime: now.toUtc(),
    );
    final due = applied.card.due;
    final updated = card.copyWith(
      state: switch (applied.card.state) {
        fsrs.State.learning => 'learning',
        fsrs.State.review => 'review',
        fsrs.State.relearning => 'relearning',
      },
      due: due,
      stability: applied.card.stability,
      difficulty: applied.card.difficulty,
      lastReview: now.toUtc(),
      reps: card.reps + 1,
      lapses:
          card.lapses +
          (card.state == 'review' && rating == Rating.again ? 1 : 0),
      learningStep: applied.card.step ?? 0,
    );
    return ScheduleResult(card: updated, interval: due.difference(now.toUtc()));
  }
}
