/// Local user preferences owned by the Settings feature.
abstract interface class SettingsRepository {
  /// Whether rating a card should trigger a haptic tap. Defaults to `true`.
  Future<bool> isHapticsEnabled();

  Future<void> setHapticsEnabled(bool enabled);

  /// Index into the three study card text sizes (0 = normal, 1 = large,
  /// 2 = extra large).
  Future<int> cardTextSizeIndex();

  Future<void> setCardTextSizeIndex(int index);

  /// Cards required per local day to hit the daily goal. Defaults to `20`.
  Future<int> dailyGoal();

  Future<void> setDailyGoal(int cards);
}

/// The complete settings record stored in SharedPreferences and backups.
class SettingsSnapshot {
  const SettingsSnapshot({
    this.dailyGoal = 20,
    this.learningSteps = const [Duration(minutes: 1), Duration(minutes: 10)],
    this.soundEnabled = false,
    this.hapticsEnabled = true,
    this.reminderTime = '20:00',
    this.remindersEnabled = false,
    this.appearance = 'system',
    this.cardTextSizeIndex = 0,
  });

  final int dailyGoal;
  final List<Duration> learningSteps;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final String reminderTime;
  final bool remindersEnabled;
  final String appearance;
  final int cardTextSizeIndex;

  SettingsSnapshot copyWith({
    int? dailyGoal,
    List<Duration>? learningSteps,
    bool? soundEnabled,
    bool? hapticsEnabled,
    String? reminderTime,
    bool? remindersEnabled,
    String? appearance,
    int? cardTextSizeIndex,
  }) => SettingsSnapshot(
    dailyGoal: dailyGoal ?? this.dailyGoal,
    learningSteps: learningSteps ?? this.learningSteps,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    reminderTime: reminderTime ?? this.reminderTime,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    appearance: appearance ?? this.appearance,
    cardTextSizeIndex: cardTextSizeIndex ?? this.cardTextSizeIndex,
  );

  Map<String, Object> toBackupJson() => {
    'dailyGoal': dailyGoal,
    'learningStepsMinutes': learningSteps
        .map((step) => step.inMinutes)
        .toList(),
    'soundEnabled': soundEnabled,
    'hapticsEnabled': hapticsEnabled,
    'reminderTime': reminderTime,
    'remindersEnabled': remindersEnabled,
    'appearance': appearance,
    'cardTextSizeIndex': cardTextSizeIndex,
  };

  factory SettingsSnapshot.fromBackupJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Backup settings must be an object.');
    }
    final goal = value['dailyGoal'];
    final steps = value['learningStepsMinutes'];
    final sound = value['soundEnabled'];
    final haptics = value['hapticsEnabled'];
    final reminderTime = value['reminderTime'];
    final reminders = value['remindersEnabled'];
    final appearance = value['appearance'];
    final textSize = value['cardTextSizeIndex'];
    if (goal is! int ||
        goal < 1 ||
        goal > 1000 ||
        steps is! List ||
        steps.isEmpty ||
        steps.any((step) => step is! int || step < 1 || step > 720) ||
        sound is! bool ||
        haptics is! bool ||
        reminderTime is! String ||
        !_validTime(reminderTime) ||
        reminders is! bool ||
        appearance is! String ||
        !const {'system', 'paper', 'slate', 'sepia'}.contains(appearance) ||
        textSize is! int ||
        textSize < 0 ||
        textSize > 2) {
      throw const FormatException('Backup settings are invalid.');
    }
    return SettingsSnapshot(
      dailyGoal: goal,
      learningSteps: [
        for (final step in steps.cast<int>()) Duration(minutes: step),
      ],
      soundEnabled: sound,
      hapticsEnabled: haptics,
      reminderTime: reminderTime,
      remindersEnabled: reminders,
      appearance: appearance,
      cardTextSizeIndex: textSize,
    );
  }
}

bool _validTime(String value) =>
    RegExp(r'^(?:[01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(value);

/// Additional P12 preferences, separate so existing lightweight P09 fakes
/// remain source-compatible.
abstract interface class SettingsPreferencesRepository {
  Future<SettingsSnapshot> readSnapshot();

  Future<void> writeSnapshot(SettingsSnapshot snapshot);
}
