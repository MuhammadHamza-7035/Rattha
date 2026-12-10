import 'package:rattha/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared-preferences backed [OnboardingRepository].
///
/// Two small flags are stored, both absent on a fresh install:
/// `onboarding_complete` and `guest_mode`.
class SharedPreferencesOnboardingRepository implements OnboardingRepository {
  const SharedPreferencesOnboardingRepository();

  static const onboardingCompleteKey = 'onboarding_complete';
  static const guestModeKey = 'guest_mode';

  @override
  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(onboardingCompleteKey) ?? false;
  }

  @override
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingCompleteKey, true);
  }

  @override
  Future<bool> isGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(guestModeKey) ?? false;
  }

  @override
  Future<void> setGuestMode({required bool guest}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(guestModeKey, guest);
  }
}
