import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/l10n/badge_labels.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/badge_medal.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/features/friends/friends_providers.dart';
import 'package:rattha/features/friends/presentation/friends_error_text.dart';
import 'package:rattha/features/friends/presentation/widgets/block_dialog.dart';
import 'package:rattha/features/friends/presentation/widgets/report_dialog.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 28 — read-only public profile plus Add/Remove, Report and Block.
class OtherProfileScreen extends ConsumerStatefulWidget {
  const OtherProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<OtherProfileScreen> createState() => _OtherProfileScreenState();
}

class _OtherProfileScreenState extends ConsumerState<OtherProfileScreen> {
  bool _busy = false;

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _refresh() {
    ref.invalidate(otherProfileProvider(widget.userId));
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      _message(success);
      _refresh();
    } on FriendsException catch (error) {
      if (!mounted) return;
      _message(friendsFailureText(AppLocalizations.of(context), error.failure));
    } catch (_) {
      if (!mounted) return;
      _message(AppLocalizations.of(context).friendsErrorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openMenu(PublicUserProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final action = await showRBottomSheet<String>(
      context: context,
      child: RBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MenuRow(
              icon: Icons.flag_outlined,
              label: l10n.otherProfileReport,
              color: colors.amberInk,
              onTap: () => Navigator.of(context).pop('report'),
            ),
            _MenuRow(
              icon: Icons.block,
              label: l10n.otherProfileBlock,
              color: colors.danger,
              onTap: () => Navigator.of(context).pop('block'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;

    if (action == 'report') {
      final reported = await showReportDialog(
        context: context,
        reportedUid: profile.uid,
        username: profile.username,
      );
      if (reported && mounted) _message(l10n.reportThanks);
      return;
    }

    final confirmed = await showBlockDialog(
      context: context,
      username: profile.username,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(friendsRepositoryProvider).blockUser(profile.uid);
      if (!mounted) return;
      _message(l10n.blockDone(profile.username));
      context.pop();
    } on FriendsException catch (error) {
      if (!mounted) return;
      _message(friendsFailureText(l10n, error.failure));
    } catch (_) {
      if (!mounted) return;
      _message(l10n.blockFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final view = ref.watch(otherProfileProvider(widget.userId));
    final data = view.value;
    final title = data?.profile == null
        ? (data?.hidden == true
              ? l10n.otherProfileUnavailableTitle
              : l10n.otherProfileTitle)
        : '@${data!.profile!.username}';

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(
              title: title,
              onBack: () => context.pop(),
              actions: [
                if (data?.profile != null)
                  RIconButton(
                    icon: Icons.more_horiz,
                    semanticLabel: l10n.otherProfileMenu,
                    onPressed: _busy ? null : () => _openMenu(data!.profile!),
                  ),
              ],
            ),
            if (ref.watch(currentAuthAccountProvider) == null)
              RCard(
                child: Text(
                  l10n.friendsGuestBody,
                  style: TextStyle(fontSize: 13, color: colors.muted),
                ),
              )
            else
              view.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(24),
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                ),
                error: (error, stack) => _Unavailable(
                  title: l10n.otherProfileLoadFailed,
                  body: l10n.friendsErrorNetwork,
                  action: RButton(
                    label: l10n.leaderboardRetry,
                    variant: RButtonVariant.secondary,
                    expand: false,
                    onPressed: _refresh,
                  ),
                ),
                data: (value) {
                  final profile = value.profile;
                  if (profile == null) {
                    return _Unavailable(
                      title: l10n.otherProfileUnavailableTitle,
                      body: l10n.otherProfileUnavailableBody,
                    );
                  }
                  return _ProfileBody(
                    profile: profile,
                    status: value.status,
                    busy: _busy,
                    onAdd: () => _run(
                      () => ref
                          .read(friendsRepositoryProvider)
                          .sendRequestToUser(profile.uid),
                      l10n.otherProfileFriendAdded,
                    ),
                    onAccept: () => _run(
                      () => ref
                          .read(friendsRepositoryProvider)
                          .acceptRequest(profile.uid),
                      l10n.otherProfileFriendAdded,
                    ),
                    onRemove: () => _run(
                      () => ref
                          .read(friendsRepositoryProvider)
                          .removeFriend(profile.uid),
                      l10n.otherProfileFriendRemoved,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.profile,
    required this.status,
    required this.busy,
    required this.onAdd,
    required this.onAccept,
    required this.onRemove,
  });

  final PublicUserProfile profile;
  final FriendLinkStatus status;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onAccept;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final joined = DateFormat.yMMM(l10n.localeName).format(profile.joinedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RCard(
          variant: RCardVariant.tonal,
          child: Column(
            children: [
              RAvatar(avatarId: profile.avatarId, size: 64),
              const SizedBox(height: 6),
              Text(
                '@${profile.username}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.otherProfileLevelJoined(profile.level, joined),
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _FriendAction(
          status: status,
          busy: busy,
          onAdd: onAdd,
          onAccept: onAccept,
          onRemove: onRemove,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                value: '${profile.currentStreak}',
                label: l10n.otherProfileBestStreak(profile.bestStreak),
                icon: Icons.local_fire_department,
                accent: colors.streak,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetricCard(
                value: number.format(profile.cardsReviewed),
                label: l10n.otherProfileCardsReviewed,
                icon: Icons.style_outlined,
                accent: colors.teal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.otherProfileShowcase,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 6),
        if (profile.showcaseBadges.isEmpty)
          RCard(
            child: Text(
              l10n.otherProfileEmptyShowcase,
              style: TextStyle(fontSize: 13, color: colors.muted),
            ),
          )
        else
          Row(
            children: [
              for (final badgeId in profile.showcaseBadges.take(3)) ...[
                Expanded(child: _ShowcaseTile(badgeId: badgeId)),
                if (badgeId != profile.showcaseBadges.take(3).last)
                  const SizedBox(width: 7),
              ],
            ],
          ),
      ],
    );
  }
}

class _FriendAction extends StatelessWidget {
  const _FriendAction({
    required this.status,
    required this.busy,
    required this.onAdd,
    required this.onAccept,
    required this.onRemove,
  });

  final FriendLinkStatus status;
  final bool busy;
  final VoidCallback onAdd;
  final VoidCallback onAccept;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (status) {
      FriendLinkStatus.friends => RButton(
        label: l10n.otherProfileRemoveFriend,
        variant: RButtonVariant.secondary,
        icon: Icons.check,
        onPressed: busy ? null : onRemove,
      ),
      FriendLinkStatus.incomingRequest => RButton(
        label: l10n.otherProfileAccept,
        onPressed: busy ? null : onAccept,
      ),
      FriendLinkStatus.self => const SizedBox.shrink(),
      FriendLinkStatus.none || FriendLinkStatus.blocked => RButton(
        label: l10n.otherProfileAddFriend,
        onPressed: busy || status == FriendLinkStatus.blocked ? null : onAdd,
      ),
    };
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.accent,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return RCard(
      padding: const EdgeInsetsDirectional.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: accent),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ShowcaseTile extends StatelessWidget {
  const _ShowcaseTile({required this.badgeId});

  final String badgeId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = badgeId.split(':');
    final family = parts.first;
    final tierName = parts.length > 1 ? parts[1] : 'bronze';
    return RCard(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: 8,
        horizontal: 5,
      ),
      child: Column(
        children: [
          BadgeMedal(tier: _medalTier(tierName), familyId: family, size: 36),
          const SizedBox(height: 4),
          Text(
            badgeTierLabel(l10n, tierName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
          ),
          Text(
            badgeFamilyLabel(l10n, family),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.colors.muted),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.title, required this.body, this.action});

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RCard(
      variant: RCardVariant.stacked,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 22, 16, 18),
      child: Column(
        children: [
          Icon(Icons.person_off_outlined, size: 34, color: colors.muted),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

BadgeTier _medalTier(String value) => switch (value) {
  'silver' => BadgeTier.silver,
  'gold' => BadgeTier.gold,
  'platinum' => BadgeTier.platinum,
  'diamond' => BadgeTier.diamond,
  _ => BadgeTier.bronze,
};
