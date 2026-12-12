import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared-preferences backed [OnboardingRepository].
///
/// Onboarding flags and the first completed-launch date are stored locally.
class SharedPreferencesOnboardingRepository implements OnboardingRepository {
  const SharedPreferencesOnboardingRepository();

  static const onboardingCompleteKey = LocalStorageKeys.onboardingComplete;
  static const guestModeKey = LocalStorageKeys.guestMode;

  @override
  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(onboardingCompleteKey) ?? false;
  }

  @override
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingCompleteKey, true);
    if (!prefs.containsKey(LocalStorageKeys.profileFirstLaunchDate)) {
      await prefs.setString(
        LocalStorageKeys.profileFirstLaunchDate,
        DateTime.now().toIso8601String(),
      );
    }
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
