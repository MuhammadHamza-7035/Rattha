import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/gamification/data/drift_gamification_repository.dart';
import 'package:rattha/features/gamification/domain/gamification_engine.dart';
import 'package:rattha/features/gamification/domain/gamification_repository.dart';
import 'package:rattha/features/gamification/domain/gamification_summary.dart';
import 'package:rattha/features/gamification/domain/streak.dart';

/// Wires the gamification data layer to the rest of the app.
final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  return DriftGamificationRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(settingsRepositoryProvider),
  );
});

/// Domain use cases for starting a session, recording answers and finishing.
final gamificationEngineProvider = Provider<GamificationEngine>((ref) {
  return GamificationEngine(ref.watch(gamificationRepositoryProvider));
});

/// Read-only summary used by Home. Tests can override this alone.
final gamificationSummaryRepositoryProvider =
    Provider<GamificationSummaryRepository>((ref) {
      return ref.watch(gamificationRepositoryProvider);
    });

/// Resolves a streak that broke while the app was closed.
///
/// Home awaits this so a freeze/loss can be shown on open, then reads the
/// refreshed summary.
final pendingStreakEventsProvider = FutureProvider<List<StreakEvent>>((ref) {
  return ref
      .watch(gamificationSummaryRepositoryProvider)
      .resolvePendingStreak(DateTime.now());
});

/// Bumped whenever XP, level, streak or the daily goal changes.
class GamificationRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final gamificationRevisionProvider =
    NotifierProvider<GamificationRevision, int>(GamificationRevision.new);
