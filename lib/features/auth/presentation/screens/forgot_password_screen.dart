import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/features/auth/presentation/auth_error_text.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 04 — password reset email with a success state.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );
  EmailError? _error;
  AuthFailure? _failure;
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final error = validateEmail(_email.text);
    setState(() {
      _error = error;
      _failure = null;
    });
    if (error != null || _busy) return;

    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(_email.text);
      if (!mounted) return;
      setState(() => _sent = true);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _backToSignIn() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutePaths.emailAuth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.forgotTitle, onBack: _backToSignIn),
            const SizedBox(height: 6),
            Center(
              child: Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: colors.mintSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: colors.teal, width: 2),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 34,
                  color: colors.tealInk,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.forgotHeadline,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.forgotBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 16),
            RCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RTextField(
                    label: l10n.authEmailLabel,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    enabled: !_busy && !_sent,
                    errorText: _error == null
                        ? null
                        : emailErrorText(l10n, _error!),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                  if (_failure != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      authFailureText(l10n, _failure!),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  RButton(
                    label: _sent ? l10n.forgotBack : l10n.forgotSend,
                    onPressed: _busy
                        ? null
                        : _sent
                        ? _backToSignIn
                        : _send,
                  ),
                ],
              ),
            ),
            if (_sent) ...[
              const SizedBox(height: 14),
              RCard(
                variant: RCardVariant.tonal,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l10n.forgotSentTitle} ',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      TextSpan(text: l10n.forgotSentBody),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                    color: colors.tealInk,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
