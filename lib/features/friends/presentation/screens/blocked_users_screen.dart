import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/features/friends/friends_providers.dart';
import 'package:rattha/features/friends/presentation/friends_error_text.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 31 — everyone the signed-in user blocked, with Unblock.
class BlockedUsersScreen extends ConsumerStatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  ConsumerState<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends ConsumerState<BlockedUsersScreen> {
  final _busy = <String>{};

  Future<void> _unblock(BlockedUserSummary user) async {
    if (_busy.contains(user.uid)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy.add(user.uid));
    try {
      await ref.read(friendsRepositoryProvider).unblockUser(user.uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.blockedUsersUnblocked(user.username))),
      );
    } on FriendsException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendsFailureText(l10n, error.failure))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.blockedUsersFailed)));
    } finally {
      if (mounted) setState(() => _busy.remove(user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final account = ref.watch(currentAuthAccountProvider);
    final blocked = ref.watch(blockedUsersProvider);

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.blockedUsersTitle, onBack: () => context.pop()),
            if (account == null)
              RCard(
                child: Text(
                  l10n.friendsGuestBody,
                  style: TextStyle(fontSize: 13, color: colors.muted),
                ),
              )
            else
              blocked.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(20),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                ),
                error: (error, stack) => RCard(
                  child: Text(
                    l10n.friendsErrorGeneric,
                    style: TextStyle(fontSize: 13, color: colors.danger),
                  ),
                ),
                data: (users) {
                  if (users.isEmpty) {
                    return RCard(
                      child: Text(
                        l10n.blockedUsersEmpty,
                        style: TextStyle(fontSize: 13, color: colors.muted),
                      ),
                    );
                  }
                  return RCard(
                    padding: EdgeInsetsDirectional.zero,
                    child: Column(
                      children: [
                        for (var index = 0; index < users.length; index++) ...[
                          if (index > 0)
                            Divider(
                              height: 1,
                              indent: 12,
                              endIndent: 12,
                              color: colors.line,
                            ),
                          _BlockedRow(
                            user: users[index],
                            busy: _busy.contains(users[index].uid),
                            onUnblock: () => _unblock(users[index]),
                          ),
                        ],
                      ],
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

class _BlockedRow extends StatelessWidget {
  const _BlockedRow({
    required this.user,
    required this.busy,
    required this.onUnblock,
  });

  final BlockedUserSummary user;
  final bool busy;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final date = DateFormat.MMMd(l10n.localeName).format(user.blockedAt);

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Row(
        children: [
          RAvatar(avatarId: user.avatarId, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '@${user.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  l10n.blockedUsersBlockedOn(date),
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          RChip(
            label: l10n.blockedUsersUnblock,
            onSelected: busy ? null : (_) => onUnblock(),
          ),
        ],
      ),
    );
  }
}
