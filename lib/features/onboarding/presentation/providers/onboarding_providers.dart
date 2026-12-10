import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/onboarding/data/repositories/shared_preferences_onboarding_repository.dart';
import 'package:rattha/features/onboarding/data/services/local_notification_permission_service.dart';
import 'package:rattha/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rattha/features/onboarding/domain/services/notification_permission_service.dart';

/// Wires the onboarding data layer to the rest of the app.
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => const SharedPreferencesOnboardingRepository(),
);

/// Used by the notification-permission screen.
final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>(
      (ref) => const LocalNotificationPermissionService(),
    );
