import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-selectable surface theme.
///
/// [system] follows the platform brightness and resolves to Paper (light)
/// or Slate (dark).
enum AppThemeMode {
  system,
  paper,
  slate,
  sepia;

  /// Resolves the concrete [ThemeData] for this mode.
  ThemeData resolve(Brightness platformBrightness) {
    return switch (this) {
      AppThemeMode.system =>
        platformBrightness == Brightness.dark ? slateTheme : paperTheme,
      AppThemeMode.paper => paperTheme,
      AppThemeMode.slate => slateTheme,
      AppThemeMode.sepia => sepiaTheme,
    };
  }
}

/// Persists the chosen surface theme in shared preferences.
class ThemeController extends Notifier<AppThemeMode> {
  static const storageKey = 'app_theme_mode';

  @override
  AppThemeMode build() {
    unawaited(_restore());
    return AppThemeMode.system;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(storageKey);
    final mode = AppThemeMode.values.asNameMap()[saved];
    if (mode != null && ref.mounted) {
      state = mode;
    }
  }

  Future<void> setMode(AppThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, mode.name);
  }
}

final themeControllerProvider = NotifierProvider<ThemeController, AppThemeMode>(
  ThemeController.new,
);
