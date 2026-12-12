import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Temporary local implementation for P09.
///
/// The real settings repository (backup-aware, synced with the rest of the
/// settings screen) arrives in P12. Reading through [SettingsRepository] now
/// keeps the study screen independent of that change.
class SharedPreferencesSettingsRepository implements SettingsRepository {
  const SharedPreferencesSettingsRepository({this.defaultHaptics = true});

  static const hapticsKey = 'settings.haptics_enabled';
  static const cardTextSizeKey = 'settings.card_text_size_index';
  static const dailyGoalKey = 'settings.daily_goal';
  static const defaultDailyGoal = 20;

  final bool defaultHaptics;

  @override
  Future<bool> isHapticsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(hapticsKey) ?? defaultHaptics;
  }

  @override
  Future<void> setHapticsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(hapticsKey, enabled);
  }

  @override
  Future<int> cardTextSizeIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(cardTextSizeKey) ?? 0;
    return value.clamp(0, 2);
  }

  @override
  Future<void> setCardTextSizeIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(cardTextSizeKey, index.clamp(0, 2));
  }

  @override
  Future<int> dailyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(dailyGoalKey) ?? defaultDailyGoal;
    return value.clamp(1, 1000);
  }

  @override
  Future<void> setDailyGoal(int cards) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(dailyGoalKey, cards.clamp(1, 1000));
  }
}
