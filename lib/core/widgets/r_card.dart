import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Container variants from `02_components_core.css`.
enum RCardVariant { flat, tonal, amber, danger, stacked }

/// Two-tier surface card. `stacked` renders the index-card depth used on
/// deck and study screens.
class RCard extends StatelessWidget {
  const RCard({
    super.key,
    required this.child,
    this.variant = RCardVariant.flat,
    this.padding,
    this.margin,
  });

  final Widget child;
  final RCardVariant variant;
  final EdgeInsetsDirectional? padding;
  final EdgeInsetsDirectional? margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.ratt;

    late final Color background;
    late final Color borderColor;
    late final Color foreground;
    late final double radius;
    late final List<BoxShadow> shadows;
    late final EdgeInsetsDirectional defaultPadding;
    var width = 2.0;

    switch (variant) {
      case RCardVariant.flat:
        background = colors.surface;
        borderColor = colors.line;
        foreground = colors.ink;
        radius = tokens.radius;
        shadows = const [];
        defaultPadding = const EdgeInsetsDirectional.all(14);
      case RCardVariant.tonal:
        background = colors.mintTint;
        borderColor = colors.teal.withValues(alpha: 0.32);
        foreground = colors.ink;
        radius = tokens.radius;
        shadows = const [];
        defaultPadding = const EdgeInsetsDirectional.all(14);
      case RCardVariant.amber:
        background = colors.amberSoft;
        borderColor = colors.amber.withValues(alpha: 0.45);
        foreground = colors.amberInk;
        radius = tokens.radius;
        shadows = const [];
        defaultPadding = const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 12,
        );
      case RCardVariant.danger:
        background = colors.dangerSoft;
        borderColor = colors.danger.withValues(alpha: 0.40);
        foreground = colors.dangerInk;
        radius = tokens.radius;
        shadows = const [];
        defaultPadding = const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 12,
        );
      case RCardVariant.stacked:
        background = colors.surface;
        borderColor = colors.line;
        foreground = colors.ink;
        radius = 24;
        shadows = [
          BoxShadow(
            color: colors.elevated,
            offset: const Offset(0, 6),
            spreadRadius: -2,
          ),
          BoxShadow(color: colors.line, offset: const Offset(0, 6)),
          BoxShadow(
            color: colors.mintSoft,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: colors.teal.withValues(alpha: 0.25),
            offset: const Offset(0, 12),
            spreadRadius: -2,
          ),
        ];
        defaultPadding = const EdgeInsetsDirectional.all(16);
        width = 2;
    }

    return Container(
      margin:
          margin ??
          (variant == RCardVariant.stacked
              ? const EdgeInsetsDirectional.only(bottom: 12)
              : null),
      padding: padding ?? defaultPadding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: width),
        boxShadow: shadows,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: child,
      ),
    );
  }
}
