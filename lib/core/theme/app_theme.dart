import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Bundled UI font. The TTF files live in `assets/fonts/`.
const kUiFontFamily = 'Nunito';

/// Bundled monospace font used by [CodeBlock].
const kMonoFontFamily = 'JetBrains Mono';

/// Material 3 theme for each Rattha surface.
///
/// All colours come from [AppColors]; no screen may define its own palette.
ThemeData _buildTheme(AppColors colors, Brightness brightness) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.tealSeed,
        brightness: brightness,
      ).copyWith(
        primary: colors.teal,
        onPrimary: colors.btnPrimaryInk,
        secondary: colors.amber,
        onSecondary: colors.onAmber,
        surface: colors.surface,
        onSurface: colors.ink,
        surfaceContainerHighest: colors.elevated,
        onSurfaceVariant: colors.muted,
        outline: colors.line,
        outlineVariant: colors.line,
        error: colors.danger,
        onError: colors.btnPrimaryInk,
        errorContainer: colors.dangerSoft,
        onErrorContainer: colors.dangerInk,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.screen,
    canvasColor: colors.screen,
    dividerColor: colors.line,
    fontFamily: kUiFontFamily,
    textTheme: _textTheme(colors),
    primaryTextTheme: _textTheme(colors),
    extensions: <ThemeExtension<dynamic>>[RattTokens(colors: colors)],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.screen,
      foregroundColor: colors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: kUiFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: colors.ink,
      ),
    ),
    iconTheme: IconThemeData(color: colors.ink),
    dividerTheme: DividerThemeData(color: colors.line, thickness: 1),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );
}

TextTheme _textTheme(AppColors colors) {
  TextStyle t(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: kUiFontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? colors.ink,
    );
  }

  return TextTheme(
    displayLarge: t(32, FontWeight.w900, height: 1.1, letterSpacing: -0.6),
    displayMedium: t(28, FontWeight.w900, height: 1.15, letterSpacing: -0.5),
    displaySmall: t(24, FontWeight.w900, height: 1.2, letterSpacing: -0.4),
    headlineLarge: t(22, FontWeight.w900, height: 1.2, letterSpacing: -0.4),
    headlineMedium: t(20, FontWeight.w900, height: 1.25),
    headlineSmall: t(18, FontWeight.w900, height: 1.3),
    titleLarge: t(16, FontWeight.w900, height: 1.3),
    titleMedium: t(15, FontWeight.w800, height: 1.35),
    titleSmall: t(14, FontWeight.w800, height: 1.4),
    bodyLarge: t(14, FontWeight.w700, height: 1.45),
    bodyMedium: t(13, FontWeight.w600, height: 1.5),
    bodySmall: t(12, FontWeight.w600, height: 1.5, color: colors.muted),
    labelLarge: t(14, FontWeight.w900, height: 1.2),
    labelMedium: t(12, FontWeight.w800, height: 1.2),
    labelSmall: t(12, FontWeight.w800, height: 1.2),
  );
}

/// Warm Paper surface.
final ThemeData paperTheme = _buildTheme(paperColors, Brightness.light);

/// Matcha Slate surface.
final ThemeData slateTheme = _buildTheme(slateColors, Brightness.dark);

/// Sepia Ink surface.
final ThemeData sepiaTheme = _buildTheme(sepiaColors, Brightness.light);
