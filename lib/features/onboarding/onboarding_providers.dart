import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/onboarding/data/repositories/shared_preferences_onboarding_repository.dart';
import 'package:rattha/features/onboarding/data/services/local_notification_permission_service.dart';
import 'package:rattha/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rattha/features/onboarding/domain/services/notification_permission_service.dart';

/// Feature-root wiring for the onboarding feature.
///
/// Kept outside `presentation/` (same pattern as `importer_providers.dart`) so
/// other features can depend on the [OnboardingRepository] interface without
/// importing another feature's presentation layer.

/// Persists the first-run flow and the guest-mode choice.
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => const SharedPreferencesOnboardingRepository(),
);

/// Used by the notification-permission screen.
final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>(
      (ref) => const LocalNotificationPermissionService(),
    );
