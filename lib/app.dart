import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/app_router.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/theme/theme_controller.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Root widget of Rattha.
///
/// Theme selection is persisted through [themeControllerProvider]; navigation
/// comes from [appRouterProvider].
class RatthaApp extends ConsumerWidget {
  const RatthaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeControllerProvider);
    final router = ref.watch(appRouterProvider);

    final (theme, darkTheme, themeMode) = switch (mode) {
      AppThemeMode.system => (paperTheme, slateTheme, ThemeMode.system),
      AppThemeMode.paper => (paperTheme, paperTheme, ThemeMode.light),
      AppThemeMode.slate => (slateTheme, slateTheme, ThemeMode.dark),
      AppThemeMode.sepia => (sepiaTheme, sepiaTheme, ThemeMode.light),
    };

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
