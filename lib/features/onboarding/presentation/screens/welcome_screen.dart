import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 02 — first-run entry point with Google / Email / guest options.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).comingSoon)),
    );
  }

  Future<void> _continueAsGuest(BuildContext context, WidgetRef ref) async {
    await ref.read(onboardingRepositoryProvider).setGuestMode(guest: true);
    if (!context.mounted) {
      return;
    }
    context.go(AppRoutePaths.notificationPermission);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                onPressed: () => _showComingSoon(context),
              ),
              const SizedBox(height: 12),
              RButton(
                label: l10n.continueWithEmail,
                variant: RButtonVariant.secondary,
                icon: Icons.mail_outline,
                onPressed: () => _showComingSoon(context),
              ),
              const SizedBox(height: 6),
              RButton(
                label: l10n.skipForNow,
                variant: RButtonVariant.text,
                onPressed: () => _continueAsGuest(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
