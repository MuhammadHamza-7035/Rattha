import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_segmented.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/features/auth/presentation/auth_error_text.dart';
import 'package:rattha/features/auth/presentation/auth_flow.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 03 — email sign in / sign up with inline validation.
class EmailAuthScreen extends ConsumerStatefulWidget {
  const EmailAuthScreen({super.key});

  @override
  ConsumerState<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends ConsumerState<EmailAuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _signUp = false;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  EmailError? _emailError;
  PasswordError? _passwordError;
  bool _confirmMismatch = false;
  AuthFailure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _setMode(int index) {
    setState(() {
      _signUp = index == 1;
      _failure = null;
      _confirmMismatch = false;
    });
  }

  bool _validate() {
    final emailError = validateEmail(_email.text);
    final passwordError = validatePassword(_password.text);
    final mismatch = _signUp && !passwordsMatch(_password.text, _confirm.text);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmMismatch = mismatch;
      _failure = null;
    });
    return emailError == null && passwordError == null && !mismatch;
  }

  Future<void> _submit() async {
    if (_busy || !_validate()) return;
    setState(() => _busy = true);
    final repository = ref.read(authRepositoryProvider);

    try {
      if (_signUp) {
        await repository.signUpEmail(
          email: _email.text,
          password: _password.text,
        );
        if (!mounted) return;
        await finishAuthFlow(context, ref, createdAccount: true);
      } else {
        await repository.signInEmail(
          email: _email.text,
          password: _password.text,
        );
        if (!mounted) return;
        await finishAuthFlow(context, ref, createdAccount: false);
      }
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      if (failure.code != AuthFailureCode.cancelled) {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _forgotPassword() {
    context.pushNamed(AppRouteNames.forgotPassword, extra: _email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.emailAuthTitle, onBack: () => context.pop()),
            RSegmented(
              segments: [l10n.authSignIn, l10n.authSignUp],
              selectedIndex: _signUp ? 1 : 0,
              onChanged: _busy ? null : _setMode,
            ),
            const SizedBox(height: 16),
            RCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RTextField(
                    label: l10n.authEmailLabel,
                    hint: 'you@email.com',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !_busy,
                    errorText: _emailError == null
                        ? null
                        : emailErrorText(l10n, _emailError!),
                    helperText: _emailError == null && _email.text.isNotEmpty
                        ? l10n.authEmailLooksGood
                        : null,
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() => _emailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  RTextField(
                    label: l10n.authPasswordLabel,
                    controller: _password,
                    obscureText: _obscurePassword,
                    textInputAction: _signUp
                        ? TextInputAction.next
                        : TextInputAction.done,
                    enabled: !_busy,
                    errorText: _passwordError == null
                        ? null
                        : passwordErrorText(l10n, _passwordError!),
                    suffixIcon: _VisibilityToggle(
                      visible: !_obscurePassword,
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                  ),
                  if (_signUp) ...[
                    const SizedBox(height: 12),
                    RTextField(
                      label: l10n.authConfirmPasswordLabel,
                      controller: _confirm,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      enabled: !_busy,
                      errorText: _confirmMismatch
                          ? l10n.authPasswordMismatch
                          : null,
                      suffixIcon: _VisibilityToggle(
                        visible: !_obscureConfirm,
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      onChanged: (_) {
                        if (_confirmMismatch) {
                          setState(() => _confirmMismatch = false);
                        }
                      },
                    ),
                  ],
                  if (!_signUp)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: RButton(
                        label: l10n.authForgotPassword,
                        variant: RButtonVariant.text,
                        expand: false,
                        onPressed: _busy ? null : _forgotPassword,
                      ),
                    ),
                  if (_failure != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      authFailureText(l10n, _failure!),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: context.colors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  RButton(
                    label: _signUp ? l10n.authSignUp : l10n.authSignIn,
                    onPressed: _busy ? null : _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisibilityToggle extends StatelessWidget {
  const _VisibilityToggle({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: AppLocalizations.of(context).authTogglePasswordVisibility,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 18,
        color: context.colors.muted,
      ),
    );
  }
}
