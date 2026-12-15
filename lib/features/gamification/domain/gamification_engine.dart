import 'package:rattha/features/gamification/domain/gamification_repository.dart';
import 'package:rattha/features/gamification/domain/streak.dart';
import 'package:rattha/features/gamification/domain/xp.dart';

/// State captured at the start of a study session.
class GamificationSessionStart {
  const GamificationSessionStart({
    required this.snapshot,
    required this.streakEvents,
  });

  final GamificationSnapshot snapshot;

  /// Pending events (freeze used / streak lost) resolved before the first card.
  final List<StreakEvent> streakEvents;
}

/// Domain use cases around the gamification repository.
class GamificationEngine {
  const GamificationEngine(this._repository);

  final GamificationRepository _repository;

  Future<GamificationSessionStart> beginSession(DateTime now) async {
    final events = await _repository.resolvePendingStreak(now);
    final snapshot = await _repository.snapshot();
    return GamificationSessionStart(snapshot: snapshot, streakEvents: events);
  }

  Future<RecordedAnswer> recordAnswer({
    required String reviewLogId,
    required XpRating rating,
    required bool firstViewOfNewCard,
    required DateTime at,
  }) {
    return _repository.recordAnswerXp(
      reviewLogId: reviewLogId,
      rating: rating,
      firstViewOfNewCard: firstViewOfNewCard,
      at: at,
    );
  }

  Future<SessionGamificationResult> finishSession({
    required GamificationSnapshot start,
    required int answeredCount,
    required DateTime startedAt,
    required DateTime at,
  }) {
    return _repository.finishSession(
      start: start,
      answeredCount: answeredCount,
      startedAt: startedAt,
      at: at,
    );
  }

  Future<void> reconcileBadgesIfNeeded() =>
      _repository.reconcileBadgesIfNeeded();
}
