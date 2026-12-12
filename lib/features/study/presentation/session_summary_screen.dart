import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/l10n/badge_labels.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/confetti_overlay.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/features/gamification/presentation/reward_presenter.dart';
import 'package:rattha/features/study/domain/session_rewards.dart';
import 'package:rattha/features/study/presentation/study_session_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 19 — session recap with stats and optional reward sections.
class SessionSummaryScreen extends ConsumerStatefulWidget {
  const SessionSummaryScreen({
    super.key,
    this.goalHit = false,
    this.rewards = SessionRewards.empty,
  });

  /// Shows the confetti celebration when the daily goal was reached.
  final bool goalHit;

  /// XP / streak / level / badge results computed when the queue finished.
  final SessionRewards rewards;

  @override
  ConsumerState<SessionSummaryScreen> createState() =>
      _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<SessionSummaryScreen> {
  bool _popupsShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showRewardPopups());
  }

  Future<void> _showRewardPopups() async {
    if (_popupsShown) return;
    _popupsShown = true;
    final state = ref.read(studySessionNotifierProvider);
    final rewards = widget.rewards.hasAny ? widget.rewards : state.rewards;
    final popups = popupsForSessionRewards(rewards);
    if (popups.isEmpty || !mounted) return;
    await RewardPresenter.show(context, popups);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(studySessionNotifierProvider);
    final rewards = widget.rewards.hasAny ? widget.rewards : state.rewards;
    final goalHit = widget.goalHit || rewards.goalHit;
    final accuracy = '${(state.accuracy * 100).round()}%';
    final timeSpent = _formatDuration(state.startedAt, DateTime.now());

    return ConfettiOverlay(
      playing: goalHit,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 14),
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        'assets/svg/flip_spark.svg',
                        width: 140,
                        height: 92,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        goalHit ? l10n.summaryGoalCrushed : l10n.summaryTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                          letterSpacing: -0.5,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              value: '${state.answeredCount}',
                              label: l10n.summaryCardsDone,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatCard(
                              value: accuracy,
                              label: l10n.summaryAccuracy,
                              valueColor: colors.pillGoodInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              value: rewards.hasXp
                                  ? l10n.summaryXpValue(rewards.xp)
                                  : l10n.summaryXpPlaceholder,
                              label: l10n.summaryXpEarned,
                              valueColor: colors.tealInk,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatCard(
                              value: timeSpent,
                              label: l10n.summaryTimeSpent,
                            ),
                          ),
                        ],
                      ),
                      if (rewards.hasStreak ||
                          rewards.hasLevelUp ||
                          rewards.hasBadges) ...[
                        const SizedBox(height: 14),
                        if (rewards.hasStreak)
                          _RewardRow(
                            label: l10n.summaryStreak,
                            value: l10n.summaryStreakDays(rewards.streakDays!),
                            valueColor: colors.streak,
                          ),
                        if (rewards.hasLevelUp) ...[
                          const SizedBox(height: 8),
                          _RewardRow(
                            label: l10n.summaryLevelProgress,
                            value: l10n.summaryLevels(
                              rewards.levelFrom!,
                              rewards.levelTo!,
                            ),
                            variant: RCardVariant.tonal,
                            valueColor: colors.tealInk,
                          ),
                        ],
                        if (rewards.hasBadges) ...[
                          const SizedBox(height: 8),
                          _RewardRow(
                            label: l10n.summaryBadge,
                            value: rewards.newBadges
                                .map(
                                  (badge) =>
                                      '${badgeFamilyLabel(l10n, badge.familyId)}'
                                      ' · '
                                      '${badgeTierLabel(l10n, badge.tierId)}',
                                )
                                .join(', '),
                            variant: RCardVariant.amber,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 14),
                child: RButton(
                  label: l10n.summaryAwesome,
                  onPressed: () => context.go(AppRoutePaths.home),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDuration(DateTime? startedAt, DateTime now) {
  if (startedAt == null) return '0s';
  final duration = now.difference(startedAt);
  if (duration.inHours > 0) {
    return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
  }
  if (duration.inMinutes > 0) {
    return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
  }
  return '${duration.inSeconds}s';
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, this.valueColor});

  final String value;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RCard(
      margin: EdgeInsetsDirectional.zero,
      padding: const EdgeInsetsDirectional.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: valueColor ?? colors.ink,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.label,
    required this.value,
    this.variant = RCardVariant.flat,
    this.valueColor,
  });

  final String label;
  final String value;
  final RCardVariant variant;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RCard(
      variant: variant,
      margin: EdgeInsetsDirectional.zero,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: variant == RCardVariant.amber
                    ? colors.amberInk
                    : colors.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color:
                    valueColor ??
                    (variant == RCardVariant.amber
                        ? colors.amberInk
                        : colors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
