import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/gamification/domain/gamification_repository.dart';
import 'package:rattha/features/gamification/gamification_providers.dart';
import 'package:rattha/features/onboarding/onboarding_providers.dart';

/// Presentation read-model for the Home tab.
///
/// Combines the guest flag with the gamification numbers so the screen never
/// talks to more than one provider.
class HomeSummary {
  const HomeSummary({
    required this.isGuest,
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
    required this.streakDays,
    required this.dailyGoalDone,
    required this.dailyGoalTarget,
    this.displayName,
    this.avatarId = 'owl',
  });

  /// True when the user skipped account creation.
  final bool isGuest;

  /// Local profile name, or `null` when unknown.
  final String? displayName;

  /// Built-in avatar id for the greeting header.
  final String avatarId;

  final int level;
  final int xpInLevel;
  final int xpForNextLevel;
  final int streakDays;
  final int dailyGoalDone;
  final int dailyGoalTarget;

  /// Guests do not earn XP, so the level / XP card is hidden for them.
  bool get showsXp => !isGuest;

  double get levelProgress =>
      xpForNextLevel <= 0 ? 0 : (xpInLevel / xpForNextLevel).clamp(0.0, 1.0);

  double get dailyGoalProgress => dailyGoalTarget <= 0
      ? 0
      : (dailyGoalDone / dailyGoalTarget).clamp(0.0, 1.0);
}

/// Builds [HomeSummary] from the guest flag and the gamification source.
///
/// The gamification numbers are placeholders until P10 wires the real engine.
class HomeSummaryNotifier extends AsyncNotifier<HomeSummary> {
  @override
  Future<HomeSummary> build() async {
    // Rebuild after studying or un-doing an answer.
    ref.watch(gamificationRevisionProvider);
    // Resolve a freeze/loss from a day the app was closed before reading.
    await ref.watch(pendingStreakEventsProvider.future);

    final onboarding = ref.watch(onboardingRepositoryProvider);
    final gamification = ref.watch(gamificationSummaryRepositoryProvider);
    if (gamification is GamificationRepository) {
      await gamification.reconcileBadgesIfNeeded();
    }
    final account = ref.watch(currentAuthAccountProvider);
    final profile = ref.watch(currentProfileProvider).value;

    // A live Firebase session always wins over the persisted guest flag.
    final isGuest = account == null ? await onboarding.isGuestMode() : false;
    final summary = await gamification.getSummary();

    return HomeSummary(
      isGuest: isGuest,
      displayName: profile?.username ?? summary.displayName,
      avatarId: profile?.avatarId ?? 'owl',
      level: summary.level,
      xpInLevel: summary.xpInLevel,
      xpForNextLevel: summary.xpForNextLevel,
      streakDays: summary.streakDays,
      dailyGoalDone: summary.dailyGoalDone,
      dailyGoalTarget: summary.dailyGoalTarget,
    );
  }
}

/// XP / level / streak / daily goal for the greeting block.
final homeSummaryProvider =
    AsyncNotifierProvider<HomeSummaryNotifier, HomeSummary>(
      HomeSummaryNotifier.new,
    );

/// Live deck tree with per-deck due / new / learning counts.
final homeDeckTreeProvider = StreamProvider<List<DeckTreeNode>>(
  (ref) => ref.watch(deckRepositoryProvider).watchTree(),
);

/// Total due cards across every deck.
///
/// Repository counts already include descendant decks, so only the roots are
/// summed here.
final homeDueTotalProvider = Provider<int>((ref) {
  final tree = ref.watch(homeDeckTreeProvider).value ?? const <DeckTreeNode>[];
  return tree.fold(0, (total, node) => total + node.dueCount);
});

/// Total new cards across every deck (roots already include descendants).
///
/// Used to decide whether the Quick 5 action is available when nothing is due.
final homeNewTotalProvider = Provider<int>((ref) {
  final tree = ref.watch(homeDeckTreeProvider).value ?? const <DeckTreeNode>[];
  return tree.fold(0, (total, node) => total + node.newCount);
});
