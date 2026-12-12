import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/l10n/badge_labels.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/badge_medal.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/features/gamification/domain/streak.dart';
import 'package:rattha/features/study/domain/session_rewards.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// One celebration shown after studying (or on Home for streak events).
sealed class RewardPopup {
  const RewardPopup();
}

final class LevelUpReward extends RewardPopup {
  const LevelUpReward(this.level);

  final int level;
}

final class BadgeReward extends RewardPopup {
  const BadgeReward({required this.familyId, required this.tierId});

  final String familyId;
  final String tierId;
}

final class StreakFreezeReward extends RewardPopup {
  const StreakFreezeReward(this.streakDays);

  final int streakDays;
}

final class StreakLostReward extends RewardPopup {
  const StreakLostReward(this.previousDays);

  final int previousDays;
}

/// Builds the ordered pop-up queue for a finished session (P1–P4).
List<RewardPopup> popupsForSessionRewards(SessionRewards rewards) {
  final popups = <RewardPopup>[];
  if (rewards.hasLevelUp) popups.add(LevelUpReward(rewards.levelTo!));
  for (final badge in rewards.newBadges) {
    popups.add(BadgeReward(familyId: badge.familyId, tierId: badge.tierId));
  }
  if (rewards.hasFreezeUsed) {
    popups.add(StreakFreezeReward(rewards.streakDays ?? 0));
  }
  if (rewards.hasStreakLost) {
    popups.add(StreakLostReward(rewards.streakLostFrom!));
  }
  return popups;
}

/// Maps pending streak events to the P3/P4 pop-ups.
List<RewardPopup> popupsForStreakEvents(List<StreakEvent> events) {
  final popups = <RewardPopup>[];
  for (final event in events) {
    switch (event) {
      case FreezeUsed(:final streakDays):
        popups.add(StreakFreezeReward(streakDays));
      case StreakLost(:final previousDays):
        popups.add(StreakLostReward(previousDays));
      case StreakContinued():
        break;
    }
  }
  return popups;
}

/// Shows celebration pop-ups one after another.
///
/// The only entry point the screens use, so ordering (P1 → P4) lives in one
/// place.
class RewardPresenter {
  const RewardPresenter._();

  /// Shows [popups] sequentially with the standard dialog backdrop.
  ///
  /// [onStartStudying] is offered by the streak-lost dialog when Home owns it.
  static Future<void> show(
    BuildContext context,
    List<RewardPopup> popups, {
    VoidCallback? onStartStudying,
  }) async {
    for (final popup in popups) {
      if (!context.mounted) return;
      await showRDialog<void>(
        context: context,
        child: _RewardDialog(popup: popup, onStartStudying: onStartStudying),
      );
    }
  }
}

class _RewardDialog extends StatelessWidget {
  const _RewardDialog({required this.popup, this.onStartStudying});

  final RewardPopup popup;
  final VoidCallback? onStartStudying;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return switch (popup) {
      LevelUpReward(:final level) => RDialog(
        centered: true,
        header: Column(
          children: [
            SvgPicture.asset(
              'assets/svg/flip_spark.svg',
              width: 145,
              height: 95,
              excludeFromSemantics: true,
            ),
            RPill(label: l10n.rewardLevelUpPill, kind: RPillKind.amber),
          ],
        ),
        title: l10n.rewardLevelUpTitle(level),
        message: l10n.rewardLevelUpBody,
        actions: [
          RButton(
            label: l10n.rewardLevelUpAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      BadgeReward(:final familyId, :final tierId) => RDialog(
        centered: true,
        header: BadgeMedal(
          tier: _tier(tierId),
          icon: _badgeIcon(familyId),
          size: 66,
        ),
        title: l10n.rewardBadgeTitle(
          badgeFamilyLabel(l10n, familyId),
          badgeTierLabel(l10n, tierId),
        ),
        message: l10n.rewardBadgeBody,
        actions: [
          RButton(
            label: l10n.rewardBadgeAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      StreakFreezeReward(:final streakDays) => RDialog(
        centered: true,
        header: _IconBadge(
          background: colors.tierPlatinum.withValues(alpha: 0.25),
          border: colors.tierPlatinum,
          child: Icon(Icons.shield_outlined, size: 34, color: colors.ink),
        ),
        title: l10n.rewardFreezeTitle,
        message: l10n.rewardFreezeBody(streakDays),
        actions: [
          RButton(
            label: l10n.rewardFreezeAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      StreakLostReward(:final previousDays) => RDialog(
        centered: true,
        header: _IconBadge(
          background: colors.elevated,
          border: colors.line,
          child: const Text('💤🔥', style: TextStyle(fontSize: 30)),
        ),
        title: l10n.rewardStreakLostTitle(previousDays),
        message: l10n.rewardStreakLostBody,
        actions: [
          RButton(
            label: onStartStudying == null
                ? l10n.rewardStreakLostDismiss
                : l10n.rewardStreakLostStart,
            onPressed: () {
              Navigator.of(context).pop();
              onStartStudying?.call();
            },
          ),
          RButton(
            label: l10n.rewardStreakLostDismiss,
            variant: RButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    };
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.background,
    required this.border,
    required this.child,
  });

  final Color background;
  final Color border;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border, width: 2),
      ),
      child: child,
    );
  }
}

BadgeTier _tier(String tierId) => switch (tierId) {
  'bronze' => BadgeTier.bronze,
  'silver' => BadgeTier.silver,
  'gold' => BadgeTier.gold,
  'platinum' => BadgeTier.platinum,
  'diamond' => BadgeTier.diamond,
  _ => BadgeTier.bronze,
};

IconData _badgeIcon(String familyId) => switch (familyId) {
  'streak' => Icons.local_fire_department,
  'decksCreated' => Icons.style_outlined,
  'goalsHit' => Icons.flag_outlined,
  'nightOwl' => Icons.nightlight_round,
  'cardsReviewed' => Icons.layers_outlined,
  'xpEarned' => Icons.bolt,
  'daysStudied' => Icons.calendar_month_outlined,
  'earlyBird' => Icons.wb_twilight,
  _ => Icons.emoji_events,
};
