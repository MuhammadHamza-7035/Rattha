import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/onboarding/domain/use_cases/resolve_start_destination.dart';

void main() {
  group('resolveStartDestination', () {
    test('first run opens Welcome', () {
      expect(
        resolveStartDestination(onboardingComplete: false),
        StartDestination.welcome,
      );
    });

    test('returning user opens Home', () {
      expect(
        resolveStartDestination(onboardingComplete: true),
        StartDestination.home,
      );
    });
  });
}
