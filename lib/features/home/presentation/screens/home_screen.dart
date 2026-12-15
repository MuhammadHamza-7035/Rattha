import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_progress_bar.dart';
import 'package:rattha/core/widgets/streak_flame.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/gamification/gamification_providers.dart';
import 'package:rattha/features/gamification/reward_presenter.dart';
import 'package:rattha/features/home/presentation/home_providers.dart';
import 'package:rattha/features/home/presentation/widgets/home_deck_tree.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 07 — Home tab.
///
/// Three states share one layout: signed-in (level bar + daily goal), guest
/// (sign-in banner instead of XP), and first run (flip-card empty state).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _safeToCheckPopups = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showStreakPopups());
  }

  Future<void> _showStreakPopups() async {
    if (_safeToCheckPopups) return;
    _safeToCheckPopups = true;
    final events = await ref.read(pendingStreakEventsProvider.future);
    if (!mounted || events.isEmpty) return;
    final popups = popupsForStreakEvents(events);
    if (popups.isEmpty) return;
    await RewardPresenter.show(
      context,
      popups,
      onStartStudying: () {
        if (!mounted) return;
        context.push('${AppRoutePaths.study}?deck=all');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(homeSummaryProvider).value;
    final tree = ref.watch(homeDeckTreeProvider);
    final totalDue = ref.watch(homeDueTotalProvider);
    final totalNew = ref.watch(homeNewTotalProvider);

    return Scaffold(
      floatingActionButton: _ImportFab(onPressed: () => _openImport(context)),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 120),
          children: [
            _GreetingHeader(summary: summary),
            const SizedBox(height: 12),
            if (summary != null) ...[
              if (summary.isGuest)
                _GuestBanner(onSignIn: () => context.go(AppRoutePaths.welcome))
              else
                _XpGoalCard(summary: summary),
            ],
            ..._deckSection(context, tree, totalDue, totalNew),
          ],
        ),
      ),
    );
  }

  List<Widget> _deckSection(
    BuildContext context,
    AsyncValue<List<DeckTreeNode>> tree,
    int totalDue,
    int totalNew,
  ) {
    final l10n = AppLocalizations.of(context);

    return tree.when(
      loading: () => const [
        // Kept static (no spinner) so the tab never animates forever while the
        // first Drift snapshot is on its way.
        SizedBox(height: 96),
      ],
      error: (error, stackTrace) => [
        _HomeEmptyState(onImport: () => _openImport(context)),
      ],
      data: (nodes) {
        if (nodes.isEmpty) {
          return [_HomeEmptyState(onImport: () => _openImport(context))];
        }
        return [
          _StudyAllDueCard(
            totalDue: totalDue,
            onPressed: totalDue > 0 ? () => _studyAllDue(context) : null,
            showQuick: totalDue > 0 || totalNew > 0,
            onQuickPressed: () => _studyQuick5(context),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeYourDecks,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: context.colors.muted,
                  ),
                ),
              ),
              Text(
                l10n.homeCountsLegend,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.colors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          HomeDeckTree(
            nodes: nodes,
            onDeckTap: (node) => _openDeck(context, node),
          ),
        ];
      },
    );
  }

  void _openImport(BuildContext context) {
    context.push(AppRoutePaths.importStart);
  }

  void _openDeck(BuildContext context, DeckTreeNode node) {
    context.pushNamed(
      AppRouteNames.deckDetail,
      pathParameters: {'id': node.deck.id},
    );
  }

  void _studyAllDue(BuildContext context) {
    context.push('${AppRoutePaths.study}?deck=all');
  }

  void _studyQuick5(BuildContext context) {
    context.push('${AppRoutePaths.study}?mode=quick');
  }
}

String _greeting(AppLocalizations l10n, DateTime now) {
  if (now.hour < 12) {
    return l10n.homeGreetingMorning;
  }
  if (now.hour < 17) {
    return l10n.homeGreetingAfternoon;
  }
  return l10n.homeGreetingEvening;
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.summary});

  final HomeSummary? summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final name = summary?.displayName ?? l10n.homeGreetingPlaceholderName;

    return Row(
      children: [
        RAvatar(avatarId: summary?.avatarId ?? 'owl', size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(l10n, DateTime.now()),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        color: colors.ink,
                      ),
                    ),
                  ),
                  if (summary != null && summary!.showsXp) ...[
                    const SizedBox(width: 6),
                    RPill(
                      label: l10n.homeLevelPill(summary!.level),
                      kind: RPillKind.due,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (summary != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: colors.streak.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: StreakFlame(
              count: summary!.streakDays,
              size: 18,
              showGlow: false,
            ),
          ),
        ],
      ],
    );
  }
}

/// XP track plus the compact daily-goal ring, signed-in only.
class _XpGoalCard extends StatelessWidget {
  const _XpGoalCard({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final number = NumberFormat.decimalPattern('en');
    final remaining = math.max(0, summary.xpForNextLevel - summary.xpInLevel);

    return RCard(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 11,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.homeXpOfLevel(
                          number.format(summary.xpInLevel),
                          number.format(summary.xpForNextLevel),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: colors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.homeXpToNextLevel(remaining, summary.level + 1),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                RProgressBar(value: summary.levelProgress),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsetsDirectional.only(start: 10),
            padding: const EdgeInsetsDirectional.only(start: 10),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: colors.line, width: 2),
              ),
            ),
            child: Row(
              children: [
                _DailyGoalRing(
                  done: summary.dailyGoalDone,
                  target: summary.dailyGoalTarget,
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeDailyLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.muted,
                      ),
                    ),
                    Text(
                      l10n.homeGoalLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: colors.amberInk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyGoalRing extends StatelessWidget {
  const _DailyGoalRing({required this.done, required this.target});

  final int done;
  final int target;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = target <= 0 ? 0.0 : (done / target).clamp(0.0, 1.0);

    return Semantics(
      label: '$done/$target',
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            startAngle: -math.pi / 2,
            endAngle: 3 * math.pi / 2,
            colors: [
              colors.amber,
              colors.amber,
              colors.elevated,
              colors.elevated,
            ],
            stops: [0, progress, progress, 1],
          ),
        ),
        child: Center(
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$done/$target',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: colors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return RCard(
      variant: RCardVariant.amber,
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeGuestTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: colors.amberInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.homeGuestBody,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: colors.amberInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          RButton(
            label: l10n.homeGuestSignIn,
            variant: RButtonVariant.amber,
            expand: false,
            onPressed: onSignIn,
          ),
        ],
      ),
    );
  }
}

class _StudyAllDueCard extends StatelessWidget {
  const _StudyAllDueCard({
    required this.totalDue,
    this.onPressed,
    this.showQuick = false,
    this.onQuickPressed,
  });

  final int totalDue;
  final VoidCallback? onPressed;
  final bool showQuick;
  final VoidCallback? onQuickPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return RCard(
      variant: RCardVariant.tonal,
      padding: const EdgeInsetsDirectional.all(10),
      margin: const EdgeInsetsDirectional.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RButton(
            label: l10n.homeStudyAllDue(totalDue),
            icon: Icons.bolt,
            onPressed: onPressed,
          ),
          if (showQuick) ...[
            const SizedBox(height: 8),
            RButton(
              label: l10n.homeQuick5,
              icon: Icons.timer_outlined,
              variant: RButtonVariant.tonal,
              onPressed: onQuickPressed,
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return RCard(
      variant: RCardVariant.stacked,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/svg/flip_spark.svg',
            width: 160,
            height: 104,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.homeEmptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.homeEmptyBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 14),
          RButton(
            label: l10n.homeImportFirstDeck,
            icon: Icons.file_download_outlined,
            onPressed: onImport,
          ),
        ],
      ),
    );
  }
}

class _ImportFab extends StatelessWidget {
  const _ImportFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      // Clears the floating pill navigation owned by [AppShell].
      padding: const EdgeInsetsDirectional.only(bottom: 78),
      child: FloatingActionButton(
        onPressed: onPressed,
        tooltip: AppLocalizations.of(context).homeImportTooltip,
        backgroundColor: colors.teal,
        foregroundColor: colors.btnPrimaryInk,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 26),
      ),
    );
  }
}
