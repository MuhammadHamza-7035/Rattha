import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Selectable sticker chip with the 4 px lip treatment.
class RChip extends StatefulWidget {
  const RChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;

  @override
  State<RChip> createState() => _RChipState();
}

class _RChipState extends State<RChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
    final enabled = widget.onSelected != null;
    final foreground = selected ? colors.btnPrimaryInk : colors.muted;
    final background = selected ? colors.teal : colors.surface;
    final borderColor = selected ? colors.tealLip : colors.line;

    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 11,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border(
          top: BorderSide(color: borderColor, width: 2),
          left: BorderSide(color: borderColor, width: 2),
          right: BorderSide(color: borderColor, width: 2),
          bottom: BorderSide(color: borderColor, width: _pressed ? 2 : 4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 14, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: foreground,
              height: 1.2,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: widget.label,
      child: SizedBox(
        height: 48,
        child: Center(
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: enabled ? () => widget.onSelected!(!selected) : null,
                onHighlightChanged: enabled
                    ? (highlighted) => setState(() => _pressed = highlighted)
                    : null,
                child: chip,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
