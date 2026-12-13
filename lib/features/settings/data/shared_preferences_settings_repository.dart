import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local settings implementation backed by SharedPreferences.
class SharedPreferencesSettingsRepository
    implements SettingsRepository, SettingsPreferencesRepository {
  const SharedPreferencesSettingsRepository({this.defaultHaptics = true});

  static const hapticsKey = 'settings.haptics_enabled';
  static const cardTextSizeKey = 'settings.card_text_size_index';
  static const dailyGoalKey = 'settings.daily_goal';
  static const learningStepsKey = 'settings.learning_steps_minutes';
  static const soundKey = 'settings.sound_enabled';
  static const reminderTimeKey = 'settings.reminder_time';
  static const remindersEnabledKey = 'settings.reminders_enabled';
  static const appearanceKey = 'app_theme_mode';
  static const defaultDailyGoal = 20;
  static const defaultLearningSteps = [1, 10];
  static const defaultReminderTime = '20:00';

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

  @override
  Future<SettingsSnapshot> readSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final steps = prefs.getStringList(learningStepsKey);
    final parsedSteps = steps
        ?.map(int.tryParse)
        .whereType<int>()
        .where((step) => step > 0 && step <= 720)
        .toList();
    final appearance = prefs.getString(appearanceKey);
    final reminderTime = prefs.getString(reminderTimeKey);
    return SettingsSnapshot(
      dailyGoal: (prefs.getInt(dailyGoalKey) ?? defaultDailyGoal).clamp(
        1,
        1000,
      ),
      learningSteps: [
        for (final step
            in parsedSteps == null || parsedSteps.isEmpty
                ? defaultLearningSteps
                : parsedSteps)
          Duration(minutes: step),
      ],
      soundEnabled: prefs.getBool(soundKey) ?? false,
      hapticsEnabled: prefs.getBool(hapticsKey) ?? defaultHaptics,
      reminderTime: reminderTime != null && _validTime(reminderTime)
          ? reminderTime
          : defaultReminderTime,
      remindersEnabled: prefs.getBool(remindersEnabledKey) ?? false,
      appearance:
          const {'system', 'paper', 'slate', 'sepia'}.contains(appearance)
          ? appearance!
          : 'system',
      cardTextSizeIndex: (prefs.getInt(cardTextSizeKey) ?? 0).clamp(0, 2),
    );
  }

  @override
  Future<void> writeSnapshot(SettingsSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = await readSnapshot();
    try {
      await prefs.setInt(dailyGoalKey, snapshot.dailyGoal.clamp(1, 1000));
      await prefs.setStringList(
        learningStepsKey,
        snapshot.learningSteps
            .map((step) => step.inMinutes.clamp(1, 720).toString())
            .toList(),
      );
      await prefs.setBool(soundKey, snapshot.soundEnabled);
      await prefs.setBool(hapticsKey, snapshot.hapticsEnabled);
      await prefs.setString(reminderTimeKey, snapshot.reminderTime);
      await prefs.setBool(remindersEnabledKey, snapshot.remindersEnabled);
      await prefs.setString(appearanceKey, snapshot.appearance);
      await prefs.setInt(
        cardTextSizeKey,
        snapshot.cardTextSizeIndex.clamp(0, 2),
      );
    } catch (_) {
      await _writeSnapshotUnchecked(prefs, previous);
      rethrow;
    }
  }

  Future<void> _writeSnapshotUnchecked(
    SharedPreferences prefs,
    SettingsSnapshot snapshot,
  ) async {
    await prefs.setInt(dailyGoalKey, snapshot.dailyGoal);
    await prefs.setStringList(
      learningStepsKey,
      snapshot.learningSteps.map((step) => '${step.inMinutes}').toList(),
    );
    await prefs.setBool(soundKey, snapshot.soundEnabled);
    await prefs.setBool(hapticsKey, snapshot.hapticsEnabled);
    await prefs.setString(reminderTimeKey, snapshot.reminderTime);
    await prefs.setBool(remindersEnabledKey, snapshot.remindersEnabled);
    await prefs.setString(appearanceKey, snapshot.appearance);
    await prefs.setInt(cardTextSizeKey, snapshot.cardTextSizeIndex);
  }
}

bool _validTime(String value) =>
    RegExp(r'^(?:[01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(value);
