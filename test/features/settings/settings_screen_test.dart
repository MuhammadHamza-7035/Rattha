import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/features/settings/presentation/settings_screen.dart';
import 'package:rattha/l10n/app_localizations.dart';

class _SettingsRepository implements SettingsPreferencesRepository {
  SettingsSnapshot snapshot = const SettingsSnapshot();

  @override
  Future<SettingsSnapshot> readSnapshot() async => snapshot;

  @override
  Future<void> writeSnapshot(SettingsSnapshot value) async {
    snapshot = value;
  }
}

void main() {
  testWidgets('settings screen does not overflow at 1.3 text scale', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Rattha',
      packageName: 'dev.rattha',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final settings = _SettingsRepository();
    final container = ProviderContainer(
      overrides: [
        settingsPreferencesRepositoryProvider.overrideWithValue(settings),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: paperTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
