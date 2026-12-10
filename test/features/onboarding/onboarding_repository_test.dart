import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/onboarding/data/repositories/shared_preferences_onboarding_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = SharedPreferencesOnboardingRepository();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('fresh install is neither onboarded nor guest', () async {
    expect(await repository.isOnboardingComplete(), isFalse);
    expect(await repository.isGuestMode(), isFalse);
  });

  test('completing onboarding persists across instances', () async {
    await repository.completeOnboarding();

    const freshInstance = SharedPreferencesOnboardingRepository();
    expect(await freshInstance.isOnboardingComplete(), isTrue);
  });

  test('guest mode can be turned on and off', () async {
    await repository.setGuestMode(guest: true);
    expect(await repository.isGuestMode(), isTrue);

    await repository.setGuestMode(guest: false);
    expect(await repository.isGuestMode(), isFalse);
  });

  test('stored prefs win over fresh-install defaults', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesOnboardingRepository.onboardingCompleteKey: true,
    });

    expect(await repository.isOnboardingComplete(), isTrue);
    expect(await repository.isGuestMode(), isFalse);
  });
}
