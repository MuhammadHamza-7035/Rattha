import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/presentation/auth_error_text.dart';
import 'package:rattha/features/onboarding/onboarding_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 30 — connected account, guest linking, sign out and deletion.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _signOut() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signOut();
      await ref.read(onboardingRepositoryProvider).setGuestMode(guest: true);
      if (mounted) _message(l10n.accountSignedOut);
    } on AuthFailure catch (failure) {
      if (mounted) _message(authFailureText(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final account = ref.read(currentAuthAccountProvider);
    if (account == null || _busy) return;
    final l10n = AppLocalizations.of(context);

    final request = await showRDialog<_DeleteRequest>(
      context: context,
      child: _DeleteAccountDialog(isPasswordAccount: account.isPasswordAccount),
    );
    if (request == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.reauthenticate(password: request.password);
      await repository.deleteAccount();
      await ref.read(onboardingRepositoryProvider).setGuestMode(guest: true);
      if (!mounted) return;
      _message(l10n.accountDeleted);
      context.go(AppRoutePaths.home);
    } on AuthFailure catch (failure) {
      if (mounted) _message(authFailureText(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final account = ref.watch(currentAuthAccountProvider);
    final profile = ref.watch(currentProfileProvider).value;

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.accountTitle, onBack: () => context.pop()),
            if (account == null)
              _GuestLinkCard(
                busy: _busy,
                onLink: () => context.go(AppRoutePaths.welcome),
              )
            else ...[
              RCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.accountConnectedLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      account.email ?? profile?.username ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (profile != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '@${profile.username}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    RPill(
                      label: account.isPasswordAccount
                          ? l10n.accountEmailLinked
                          : l10n.accountGoogleLinked,
                      kind: RPillKind.good,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.accountLocalData,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 14),
              RButton(
                label: l10n.accountSignOut,
                variant: RButtonVariant.secondary,
                onPressed: _busy ? null : _signOut,
              ),
              const SizedBox(height: 18),
              RCard(
                variant: RCardVariant.danger,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.accountDangerTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.accountDangerBody,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RButton(
                      label: l10n.accountDeleteButton,
                      variant: RButtonVariant.danger,
                      onPressed: _busy ? null : _deleteAccount,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GuestLinkCard extends StatelessWidget {
  const _GuestLinkCard({required this.busy, required this.onLink});

  final bool busy;
  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RCard(
      variant: RCardVariant.tonal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.accountGuestTitle,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.accountLinkBody,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.accountLocalData,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          RButton(
            label: l10n.accountLinkAction,
            variant: RButtonVariant.tonal,
            onPressed: busy ? null : onLink,
          ),
        ],
      ),
    );
  }
}

class _DeleteRequest {
  const _DeleteRequest(this.password);

  final String? password;
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.isPasswordAccount});

  final bool isPasswordAccount;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _word = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _word.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typed = _word.text.trim();
    final wordMatches = typed == l10n.accountDeleteConfirmWord;
    final canDelete =
        wordMatches && (!widget.isPasswordAccount || _password.text.isNotEmpty);

    return RDialog(
      title: l10n.accountDeleteDialogTitle,
      message: l10n.accountDeleteDialogBody,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isPasswordAccount) ...[
            RTextField(
              label: l10n.authPasswordLabel,
              hint: l10n.accountDeletePasswordHint,
              controller: _password,
              obscureText: _obscure,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                tooltip: l10n.authTogglePasswordVisibility,
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: context.colors.muted,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
          ],
          RTextField(
            label: l10n.accountDeleteConfirmHint,
            controller: _word,
            onChanged: (_) => setState(() {}),
            errorText: typed.isNotEmpty && !wordMatches
                ? l10n.accountDeleteWrongWord
                : null,
          ),
        ],
      ),
      actions: [
        RButton(
          label: l10n.settingsCancel,
          variant: RButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        RButton(
          label: l10n.accountDeleteConfirm,
          variant: RButtonVariant.danger,
          onPressed: canDelete
              ? () => Navigator.of(context).pop(
                  _DeleteRequest(
                    widget.isPasswordAccount ? _password.text : null,
                  ),
                )
              : null,
        ),
      ],
    );
  }
}
