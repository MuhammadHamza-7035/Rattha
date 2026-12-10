import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ThemeController updates state and persists the chosen mode', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(themeControllerProvider.notifier);
    await controller.setMode(AppThemeMode.sepia);

    expect(container.read(themeControllerProvider), AppThemeMode.sepia);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(ThemeController.storageKey),
      AppThemeMode.sepia.name,
    );
  });
}
