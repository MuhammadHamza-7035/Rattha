import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/features/onboarding/domain/use_cases/resolve_start_destination.dart';
import 'package:rattha/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// How long the brand canvas stays visible before routing.
const kSplashMinimumDuration = Duration(milliseconds: 1200);

/// Screen 01 — teal launch canvas with the logo and a striped progress bar.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeIn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void initState() {
    super.initState();
    _fadeIn.forward();
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _fadeIn.dispose();
    super.dispose();
  }

  /// Waits for both the persisted flag and the minimum splash time, then
  /// routes to Welcome (first run) or Home (returning user).
  Future<void> _bootstrap() async {
    final results = await Future.wait<Object?>([
      ref.read(onboardingRepositoryProvider).isOnboardingComplete(),
      Future<void>.delayed(kSplashMinimumDuration),
    ]);
    if (!mounted) {
      return;
    }

    final destination = resolveStartDestination(
      onboardingComplete: results.first! as bool,
    );
    context.go(switch (destination) {
      StartDestination.welcome => AppRoutePaths.welcome,
      StartDestination.home => AppRoutePaths.home,
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [colors.teal, colors.tealLip],
          ),
        ),
        child: CustomPaint(
          painter: _DotPatternPainter(
            color: colors.btnPrimaryInk.withValues(alpha: 0.12),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeIn,
              child: Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsetsDirectional.all(18),
                        decoration: BoxDecoration(
                          color: colors.btnPrimaryInk.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: colors.bezel.withValues(alpha: 0.22),
                              offset: const Offset(0, 16),
                              blurRadius: 36,
                            ),
                          ],
                        ),
                        child: SvgPicture.asset(
                          'assets/svg/r_card_icon.svg',
                          width: 86,
                          height: 86,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.appName,
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.4,
                          color: colors.btnPrimaryInk,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.mintSoft,
                        ),
                      ),
                      const SizedBox(height: 26),
                      const SizedBox(
                        width: 130,
                        child: _SplashProgress(value: 0.55),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White-on-teal progress track for the launch canvas.
class _SplashProgress extends StatelessWidget {
  const _SplashProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 12,
      decoration: BoxDecoration(
        color: colors.btnPrimaryInk.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: colors.amber,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sparse dot grid from the splash artwork.
class _DotPatternPainter extends CustomPainter {
  const _DotPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 20.0;
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
