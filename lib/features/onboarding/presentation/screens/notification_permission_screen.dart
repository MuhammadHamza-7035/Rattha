import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 06 — gentle reminder explanation plus the Android permission prompt.
class NotificationPermissionScreen extends ConsumerStatefulWidget {
  const NotificationPermissionScreen({super.key});

  @override
  ConsumerState<NotificationPermissionScreen> createState() =>
      _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState
    extends ConsumerState<NotificationPermissionScreen> {
  bool _busy = false;

  /// Finishes onboarding and lands on Home. The system answer is recorded by
  /// the OS; a denial must never block the app.
  Future<void> _finish({required bool requestPermission}) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);

    if (requestPermission) {
      await ref.read(notificationPermissionServiceProvider).requestPermission();
    }
    await ref.read(onboardingRepositoryProvider).completeOnboarding();

    if (!mounted) {
      return;
    }
    context.go(AppRoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final reminderTime = MaterialLocalizations.of(context).formatTimeOfDay(
      const TimeOfDay(hour: 20, minute: 0),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 36, 24, 14),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: colors.amberSoft,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: colors.amber, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: colors.amber.withValues(alpha: 0.22),
                                offset: const Offset(0, 10),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.notifications_active_rounded,
                            size: 44,
                            color: colors.amberInk,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.notificationTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            letterSpacing: -0.8,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.notificationBody(reminderTime),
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
                label: l10n.enableReminders,
                icon: Icons.notifications_none,
                onPressed: _busy
                    ? null
                    : () => _finish(requestPermission: true),
              ),
              const SizedBox(height: 6),
              RButton(
                label: l10n.notNow,
                variant: RButtonVariant.text,
                onPressed: _busy
                    ? null
                    : () => _finish(requestPermission: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
