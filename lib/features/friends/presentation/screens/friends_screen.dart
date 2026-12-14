import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/friends/domain/friend_code.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/features/friends/friends_providers.dart';
import 'package:rattha/features/friends/presentation/friends_error_text.dart';
import 'package:rattha/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Screen 27 — friend code, add by code, pending requests and friends.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _code = TextEditingController();
  final _busyRequests = <String>{};
  String? _codeError;
  bool _sending = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _copyCode(String code) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: formatFriendCode(code)));
    if (mounted) _message(l10n.friendsCopied);
  }

  Future<void> _shareCode(String code, String username) async {
    final l10n = AppLocalizations.of(context);
    await SharePlus.instance.share(
      ShareParams(
        text: l10n.friendsShareMessage(formatFriendCode(code)),
        subject: '@$username',
      ),
    );
  }

  Future<void> _addByCode() async {
    final l10n = AppLocalizations.of(context);
    final value = _code.text;
    if (!isValidFriendCode(value)) {
      setState(() => _codeError = l10n.friendsErrorInvalidCode);
      return;
    }
    setState(() {
      _sending = true;
      _codeError = null;
    });
    try {
      await ref.read(friendsRepositoryProvider).sendRequestByCode(value);
      if (!mounted) return;
      _code.clear();
      _message(l10n.friendsRequestSent);
    } on FriendsException catch (error) {
      if (!mounted) return;
      setState(() => _codeError = friendsFailureText(l10n, error.failure));
    } catch (_) {
      if (!mounted) return;
      setState(() => _codeError = l10n.friendsErrorGeneric);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _accept(FriendRequestSummary request) async {
    if (_busyRequests.contains(request.uid)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busyRequests.add(request.uid));
    try {
      await ref.read(friendsRepositoryProvider).acceptRequest(request.uid);
    } on FriendsException catch (error) {
      if (mounted) _message(friendsFailureText(l10n, error.failure));
    } finally {
      if (mounted) setState(() => _busyRequests.remove(request.uid));
    }
  }

  Future<void> _decline(FriendRequestSummary request) async {
    if (_busyRequests.contains(request.uid)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busyRequests.add(request.uid));
    try {
      await ref.read(friendsRepositoryProvider).declineRequest(request.uid);
    } on FriendsException catch (error) {
      if (mounted) _message(friendsFailureText(l10n, error.failure));
    } finally {
      if (mounted) setState(() => _busyRequests.remove(request.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final account = ref.watch(currentAuthAccountProvider);

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.friendsTitle, onBack: () => context.pop()),
            if (account == null)
              _GuestFriends(onSignIn: () => context.go(AppRoutePaths.welcome))
            else ...[
              _FriendCodeCard(
                onCopy: _copyCode,
                onShare: (code, username) => _shareCode(code, username),
                username: ref.watch(currentProfileProvider).value?.username,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: RTextField(
                      hint: l10n.friendsAddByCodeHint,
                      controller: _code,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.done,
                      enabled: !_sending,
                      errorText: _codeError,
                      onChanged: (_) {
                        if (_codeError != null) {
                          setState(() => _codeError = null);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  RButton(
                    label: l10n.friendsAdd,
                    expand: false,
                    onPressed: _sending ? null : _addByCode,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _RequestsSection(
                busyRequests: _busyRequests,
                onAccept: _accept,
                onDecline: _decline,
              ),
              _FriendsSection(
                onOpen: (uid) => context.pushNamed(
                  AppRouteNames.otherProfile,
                  pathParameters: {'userId': uid},
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FriendCodeCard extends ConsumerWidget {
  const _FriendCodeCard({
    required this.onCopy,
    required this.onShare,
    required this.username,
  });

  final Future<void> Function(String code) onCopy;
  final Future<void> Function(String code, String username) onShare;
  final String? username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final code = ref.watch(friendCodeProvider);

    return RCard(
      variant: RCardVariant.tonal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.friendsFriendCodeLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: colors.tealInk,
            ),
          ),
          const SizedBox(height: 6),
          code.when(
            loading: () => SizedBox(
              height: 26,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colors.teal,
                  ),
                ),
              ),
            ),
            error: (error, stack) => Text(
              l10n.friendsCodeFailed,
              style: TextStyle(fontSize: 12, color: colors.danger),
            ),
            data: (value) => Row(
              children: [
                Expanded(
                  child: Text(
                    formatFriendCode(value),
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: colors.tealInk,
                    ),
                  ),
                ),
                RChip(
                  label: l10n.friendsCopy,
                  selected: true,
                  onSelected: (_) => onCopy(value),
                ),
                const SizedBox(width: 4),
                RChip(
                  label: l10n.friendsShare,
                  onSelected: (_) => onShare(value, username ?? ''),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestsSection extends ConsumerWidget {
  const _RequestsSection({
    required this.busyRequests,
    required this.onAccept,
    required this.onDecline,
  });

  final Set<String> busyRequests;
  final Future<void> Function(FriendRequestSummary request) onAccept;
  final Future<void> Function(FriendRequestSummary request) onDecline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final requests = ref.watch(incomingRequestsProvider);

    return requests.when(
      loading: () => const SizedBox.shrink(),
      error: (error, stack) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionLabel(l10n.friendsPendingHeading(items.length)),
            const SizedBox(height: 6),
            for (final request in items)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 8),
                child: RCard(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      RAvatar(avatarId: request.avatarId, size: 28),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '@${request.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      RChip(
                        label: l10n.friendsAccept,
                        selected: true,
                        onSelected: busyRequests.contains(request.uid)
                            ? null
                            : (_) => onAccept(request),
                      ),
                      const SizedBox(width: 4),
                      RChip(
                        label: l10n.friendsDecline,
                        onSelected: busyRequests.contains(request.uid)
                            ? null
                            : (_) => onDecline(request),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Divider(color: colors.line, height: 1),
            const SizedBox(height: 14),
          ],
        );
      },
    );
  }
}

class _FriendsSection extends ConsumerWidget {
  const _FriendsSection({required this.onOpen});

  final void Function(String uid) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final friends = ref.watch(friendsListProvider);

    return friends.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsetsDirectional.all(16),
          child: SizedBox(
            width: 22,
            height: 22,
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
      data: (items) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionLabel(l10n.friendsFriendsHeading(items.length)),
            const SizedBox(height: 6),
            if (items.isEmpty)
              RCard(
                child: Text(
                  l10n.friendsEmpty,
                  style: TextStyle(fontSize: 13, color: colors.muted),
                ),
              )
            else
              RCard(
                padding: EdgeInsetsDirectional.zero,
                child: Column(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      _FriendRow(
                        friend: items[index],
                        last: index == items.length - 1,
                        onTap: () => onOpen(items[index].uid),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({
    required this.friend,
    required this.last,
    required this.onTap,
  });

  final FriendSummary friend;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
                    bottom: BorderSide(
                      color: colors.line.withValues(alpha: 0.6),
                    ),
                  ),
          ),
          child: Row(
            children: [
              RAvatar(avatarId: friend.avatarId, size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '@${friend.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.local_fire_department, size: 15, color: colors.streak),
              const SizedBox(width: 2),
              Text(
                '${friend.currentStreak}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: colors.streak,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 16, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
        color: context.colors.muted,
      ),
    );
  }
}

class _GuestFriends extends StatelessWidget {
  const _GuestFriends({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return RCard(
      variant: RCardVariant.stacked,
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 34, color: colors.muted),
          const SizedBox(height: 8),
          Text(
            l10n.friendsGuestTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.friendsGuestBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 14),
          RButton(label: l10n.friendsGuestCta, onPressed: onSignIn),
        ],
      ),
    );
  }
}
