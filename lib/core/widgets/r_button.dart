import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Tactile button variants from `02_components_core.css`.
enum RButtonVariant { primary, amber, secondary, tonal, danger, text }

/// Chunky 3D button with a 4 px bottom lip.
///
/// While pressed the button drops 2 px and the lip shrinks to 2 px.
class RButton extends StatefulWidget {
  const RButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = RButtonVariant.primary,
    this.icon,
    this.expand = true,
    this.textAlign = TextAlign.center,
  });

  final String label;
  final VoidCallback? onPressed;
  final RButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final TextAlign textAlign;

  @override
  State<RButton> createState() => _RButtonState();
}

class _RButtonState extends State<RButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spec = _ButtonSpec.of(widget.variant, colors);
    final enabled = widget.onPressed != null;

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: spec.foreground),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: widget.textAlign,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: spec.fontSize,
              fontWeight: spec.weight,
              color: spec.foreground,
              height: 1.2,
            ),
          ),
        ),
      ],
    );

    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      width: widget.expand ? double.infinity : null,
      constraints: BoxConstraints(minHeight: spec.minHeight),
      padding: spec.padding,
      transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
      decoration: BoxDecoration(
        color: spec.background,
        borderRadius: BorderRadius.circular(spec.radius),
        border: spec.border(_pressed),
      ),
      child: content,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(spec.radius),
            onTap: widget.onPressed,
            onHighlightChanged: enabled
                ? (highlighted) => setState(() => _pressed = highlighted)
                : null,
            child: body,
          ),
        ),
      ),
    );
  }
}

@immutable
class _ButtonSpec {
  const _ButtonSpec({
    required this.background,
    required this.foreground,
    this.lip,
    this.borderColor,
    required this.radius,
    required this.minHeight,
    required this.padding,
    required this.fontSize,
    required this.weight,
    this.hasBorder = false,
  });

  factory _ButtonSpec.of(RButtonVariant variant, AppColors colors) {
    switch (variant) {
      case RButtonVariant.primary:
        return _ButtonSpec(
          background: colors.teal,
          foreground: colors.btnPrimaryInk,
          lip: colors.tealLip,
          radius: 18,
          minHeight: 48,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          fontSize: 14,
          weight: FontWeight.w900,
        );
      case RButtonVariant.amber:
        return _ButtonSpec(
          background: colors.amber,
          foreground: colors.onAmber,
          lip: colors.amberLip,
          radius: 18,
          minHeight: 48,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          fontSize: 14,
          weight: FontWeight.w900,
        );
      case RButtonVariant.secondary:
        return _ButtonSpec(
          background: colors.surface,
          foreground: colors.ink,
          lip: colors.line,
          borderColor: colors.line,
          radius: 18,
          minHeight: 48,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          fontSize: 13,
          weight: FontWeight.w800,
          hasBorder: true,
        );
      case RButtonVariant.tonal:
        return _ButtonSpec(
          background: colors.mintSoft,
          foreground: colors.tealInk,
          lip: colors.teal.withValues(alpha: 0.30),
          borderColor: colors.teal.withValues(alpha: 0.30),
          radius: 16,
          minHeight: 48,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          fontSize: 13,
          weight: FontWeight.w900,
          hasBorder: true,
        );
      case RButtonVariant.danger:
        return _ButtonSpec(
          background: colors.dangerSoft,
          foreground: colors.dangerInk,
          lip: colors.danger,
          borderColor: colors.danger,
          radius: 16,
          minHeight: 48,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          fontSize: 13,
          weight: FontWeight.w900,
          hasBorder: true,
        );
      case RButtonVariant.text:
        return _ButtonSpec(
          background: Colors.transparent,
          foreground: colors.tealInk,
          radius: 14,
          minHeight: 48,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          fontSize: 13,
          weight: FontWeight.w800,
        );
    }
  }

  final Color background;
  final Color foreground;
  final Color? lip;
  final Color? borderColor;
  final double radius;
  final double minHeight;
  final EdgeInsetsDirectional padding;
  final double fontSize;
  final FontWeight weight;
  final bool hasBorder;

  BoxBorder? border(bool pressed) {
    final outer = borderColor;
    final lipColor = lip;
    if (outer == null || lipColor == null) {
      if (lipColor == null) {
        return null;
      }
      return Border(
        bottom: BorderSide(color: lipColor, width: pressed ? 2 : 4),
      );
    }
    return BorderDirectional(
      top: BorderSide(color: outer, width: 2),
      start: BorderSide(color: outer, width: 2),
      end: BorderSide(color: outer, width: 2),
      bottom: BorderSide(color: lipColor, width: pressed ? 2 : 4),
    );
  }
}
