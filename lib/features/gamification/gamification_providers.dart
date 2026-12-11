import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/gamification/data/in_memory_gamification_summary_repository.dart';
import 'package:rattha/features/gamification/domain/gamification_summary.dart';

/// Wires the gamification data layer to the rest of the app.
///
/// REPLACED IN P10: swap the in-memory repository for the Drift-backed engine.
final gamificationSummaryRepositoryProvider =
    Provider<GamificationSummaryRepository>(
      (ref) => const InMemoryGamificationSummaryRepository(),
    );
