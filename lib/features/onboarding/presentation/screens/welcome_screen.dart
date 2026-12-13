import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/presentation/auth_error_text.dart';
import 'package:rattha/features/auth/presentation/auth_flow.dart';
import 'package:rattha/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 02 — first-run entry point with Google / Email / guest options.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _busy = false;

  Future<void> _continueAsGuest() async {
    await ref.read(onboardingRepositoryProvider).setGuestMode(guest: true);
    if (!mounted) return;
    context.go(AppRoutePaths.notificationPermission);
  }

  Future<void> _continueWithGoogle() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signInGoogle();
      if (!mounted) return;
      await finishAuthFlow(context, ref, createdAccount: false);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      if (failure.code != AuthFailureCode.cancelled) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(authFailureText(l10n, failure))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 26, 24, 10),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          'assets/svg/flip_spark.svg',
                          width: 200,
                          height: 130,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 8),
                        RPill(
                          label: l10n.welcomeBadge,
                          kind: RPillKind.amber,
                          icon: Icons.bolt,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.welcomeTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            letterSpacing: -0.8,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.welcomeSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              RButton(
                label: l10n.continueWithGoogle,
                icon: Icons.g_mobiledata,
                onPressed: _busy ? null : _continueWithGoogle,
              ),
              const SizedBox(height: 12),
              RButton(
                label: l10n.continueWithEmail,
                variant: RButtonVariant.secondary,
                icon: Icons.mail_outline,
                onPressed: _busy
                    ? null
                    : () => context.pushNamed(AppRouteNames.emailAuth),
              ),
              const SizedBox(height: 6),
              RButton(
                label: l10n.skipForNow,
                variant: RButtonVariant.text,
                onPressed: _busy ? null : _continueAsGuest,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
