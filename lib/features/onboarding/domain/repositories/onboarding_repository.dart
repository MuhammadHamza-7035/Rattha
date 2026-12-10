/// Persists whether the first-run flow has been completed and whether the user
/// chose to stay in guest mode.
abstract interface class OnboardingRepository {
  /// True once the user has left the onboarding flow (`Splash` → `Welcome` →
  /// notification permission).
  Future<bool> isOnboardingComplete();

  /// Marks onboarding as finished so the next cold start lands on Home.
  Future<void> completeOnboarding();

  /// True when the user skipped account creation.
  Future<bool> isGuestMode();

  /// Remembers whether the user is browsing as a guest.
  Future<void> setGuestMode({required bool guest});
}
