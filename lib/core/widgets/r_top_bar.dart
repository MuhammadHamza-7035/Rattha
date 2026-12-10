import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Squared tactile icon button used by top bars and inline actions.
class RIconButton extends StatefulWidget {
  const RIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  State<RIconButton> createState() => _RIconButtonState();
}

class _RIconButtonState extends State<RIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = widget.onPressed != null;

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      width: 40,
      height: 40,
      transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border(
          top: BorderSide(color: colors.line, width: 2),
          left: BorderSide(color: colors.line, width: 2),
          right: BorderSide(color: colors.line, width: 2),
          bottom: BorderSide(color: colors.line, width: _pressed ? 2 : 4),
        ),
      ),
      child: Icon(widget.icon, size: 18, color: colors.ink),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: widget.onPressed,
                onHighlightChanged: enabled
                    ? (highlighted) => setState(() => _pressed = highlighted)
                    : null,
                child: button,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact screen header with optional back button, subtitle and actions.
class RTopBar extends StatelessWidget {
  const RTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 14),
      child: Row(
        children: [
          if (onBack != null) ...[
            RIconButton(
              icon: Icons.arrow_back,
              semanticLabel: MaterialLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: onBack,
            ),
            const SizedBox(width: 8),
          ] else if (leading != null) ...[
            leading!,
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: colors.ink,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 6), action],
        ],
      ),
    );
  }
}
