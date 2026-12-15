import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Pill segmented control (two or more segments).
class RSegmented extends StatelessWidget {
  const RSegmented({
    super.key,
    required this.segments,
    required this.selectedIndex,
    this.onChanged,
  }) : assert(segments.length >= 2, 'RSegmented needs at least two segments');

  final List<String> segments;
  final int selectedIndex;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onChanged != null;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 4,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.line, width: 2),
      ),
      child: Row(
        children: [
          for (var index = 0; index < segments.length; index++)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == selectedIndex,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled ? () => onChanged!(index) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: index == selectedIndex
                          ? colors.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: index == selectedIndex
                          ? [
                              BoxShadow(
                                color: colors.ink.withValues(alpha: 0.14),
                                offset: const Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ]
                          : const [],
                    ),
                    child: Text(
                      segments[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: index == selectedIndex
                            ? colors.tealInk
                            : colors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
