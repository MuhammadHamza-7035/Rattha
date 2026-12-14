import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/onboarding/onboarding_providers.dart';

/// Shared post-sign-in routing used by Welcome and the Email screen.
///
/// Guests are local-only, so signing in never touches decks or review history.
Future<void> finishAuthFlow(
  BuildContext context,
  WidgetRef ref, {
  required bool createdAccount,
}) async {
  final onboarding = ref.read(onboardingRepositoryProvider);
  await onboarding.setGuestMode(guest: false);

  if (createdAccount) {
    if (context.mounted) context.go(AppRoutePaths.createProfile);
    return;
  }

  final repository = ref.read(authRepositoryProvider);
  final account = repository.currentAccount;
  final profile = account == null
      ? null
      : await repository.fetchProfile(account.uid);
  if (!context.mounted) return;

  if (profile == null) {
    context.go(AppRoutePaths.createProfile);
    return;
  }

  final onboardingComplete = await onboarding.isOnboardingComplete();
  if (!context.mounted) return;
  if (!onboardingComplete) {
    context.go(AppRoutePaths.notificationPermission);
    return;
  }
  await onboarding.completeOnboarding();
  if (context.mounted) context.go(AppRoutePaths.home);
}

/// Called by Create Profile after the shared profile document is written.
Future<void> finishProfileCreation(BuildContext context, WidgetRef ref) async {
  final onboarding = ref.read(onboardingRepositoryProvider);
  final wasComplete = await onboarding.isOnboardingComplete();
  await onboarding.setGuestMode(guest: false);
  if (!context.mounted) return;
  if (wasComplete) {
    await onboarding.completeOnboarding();
    if (context.mounted) context.go(AppRoutePaths.home);
    return;
  }
  context.go(AppRoutePaths.notificationPermission);
}
