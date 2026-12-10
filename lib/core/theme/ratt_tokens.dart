import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';

/// Rattha design tokens exposed through `ThemeData.extensions`.
///
/// Access them with `context.ratt` or `context.colors`.
@immutable
class RattTokens extends ThemeExtension<RattTokens> {
  const RattTokens({required this.colors});

  /// Palette for the active surface theme.
  final AppColors colors;

  double get radius => colors.radius;
  double get radiusSm => colors.radiusSm;
  List<BoxShadow> get cardShadow => colors.cardShadow;
  List<BoxShadow> get shadow => colors.shadow;

  @override
  RattTokens copyWith({AppColors? colors}) {
    return RattTokens(colors: colors ?? this.colors);
  }

  @override
  RattTokens lerp(covariant RattTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return RattTokens(colors: lerpAppColors(colors, other.colors, t));
  }
}

/// Fallback used only if a widget is rendered without the Rattha theme.
const _fallbackTokens = RattTokens(colors: paperColors);

extension RattThemeContext on BuildContext {
  /// Full token set for the active theme.
  RattTokens get ratt =>
      Theme.of(this).extension<RattTokens>() ?? _fallbackTokens;

  /// Palette shortcut for the active theme.
  AppColors get colors => ratt.colors;

  /// True when the user asked the platform to reduce motion.
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}
