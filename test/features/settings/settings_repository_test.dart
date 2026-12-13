import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferencesSettingsRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = const SharedPreferencesSettingsRepository();
  });

  test('uses the P12 defaults', () async {
    final settings = await repository.readSnapshot();

    expect(settings.dailyGoal, 20);
    expect(settings.learningSteps, const [
      Duration(minutes: 1),
      Duration(minutes: 10),
    ]);
    expect(settings.soundEnabled, isFalse);
    expect(settings.hapticsEnabled, isTrue);
    expect(settings.reminderTime, '20:00');
    expect(settings.remindersEnabled, isFalse);
    expect(settings.appearance, 'system');
    expect(settings.cardTextSizeIndex, 0);
  });

  test('persists and reloads the complete settings snapshot', () async {
    const settings = SettingsSnapshot(
      dailyGoal: 35,
      learningSteps: [Duration(minutes: 2), Duration(minutes: 15)],
      soundEnabled: true,
      hapticsEnabled: false,
      reminderTime: '07:45',
      remindersEnabled: true,
      appearance: 'sepia',
      cardTextSizeIndex: 2,
    );

    await repository.writeSnapshot(settings);

    expect(await repository.readSnapshot(), _sameSettings(settings));
  });
}

Matcher _sameSettings(SettingsSnapshot expected) => predicate(
  (actual) =>
      actual is SettingsSnapshot &&
      actual.dailyGoal == expected.dailyGoal &&
      _sameList(actual.learningSteps, expected.learningSteps) &&
      actual.soundEnabled == expected.soundEnabled &&
      actual.hapticsEnabled == expected.hapticsEnabled &&
      actual.reminderTime == expected.reminderTime &&
      actual.remindersEnabled == expected.remindersEnabled &&
      actual.appearance == expected.appearance &&
      actual.cardTextSizeIndex == expected.cardTextSizeIndex,
  'matches all settings',
);

bool _sameList(List<Duration> a, List<Duration> b) =>
    a.length == b.length && a.indexed.every((entry) => entry.$2 == b[entry.$1]);
