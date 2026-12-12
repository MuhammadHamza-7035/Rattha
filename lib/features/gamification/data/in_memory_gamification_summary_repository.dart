import 'package:rattha/features/gamification/domain/gamification_summary.dart';
import 'package:rattha/features/gamification/domain/streak.dart';

/// Legacy placeholder from P07, kept only so older tests and imports compile.
///
/// REPLACED IN P10 by `DriftGamificationRepository`. Nothing in the app wires
/// this class any more.
@Deprecated('Use DriftGamificationRepository (wired by gamification_providers)')
class InMemoryGamificationSummaryRepository
    implements GamificationSummaryRepository {
  const InMemoryGamificationSummaryRepository({
    this.summary = _placeholderSummary,
  });

  final GamificationSummary summary;

  static const _placeholderSummary = GamificationSummary(
    level: 12,
    xpInLevel: 1640,
    xpForNextLevel: 2000,
    streakDays: 14,
    dailyGoalDone: 24,
    dailyGoalTarget: 30,
  );

  @override
  Future<GamificationSummary> getSummary() async => summary;

  @override
  Future<List<StreakEvent>> resolvePendingStreak(DateTime now) async =>
      const [];
}
