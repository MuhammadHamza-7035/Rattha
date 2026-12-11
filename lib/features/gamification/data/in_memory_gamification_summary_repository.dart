import 'package:rattha/features/gamification/domain/gamification_summary.dart';

/// Placeholder gamification data for the Home tab.
///
/// REPLACED IN P10 by the real XP / level / streak engine backed by Drift.
/// Nothing here is persisted; the numbers are copied from the design sample so
/// Home can be built and reviewed before the engine exists.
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
}
