/// Where a cold start should land after the splash animation.
enum StartDestination { welcome, home }

/// Decides the post-splash destination.
///
/// First run shows [StartDestination.welcome]; every later launch goes
/// straight to [StartDestination.home].
StartDestination resolveStartDestination({required bool onboardingComplete}) {
  return onboardingComplete ? StartDestination.home : StartDestination.welcome;
}
