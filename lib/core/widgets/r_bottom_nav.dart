import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// One destination in [RBottomNav].
@immutable
class RBottomNavItem {
  const RBottomNavItem({
    required this.icon,
    required this.label,
    this.showDot = false,
  });

  final IconData icon;
  final String label;
  final bool showDot;
}

/// Floating pill bottom navigation with three tabs and optional dots.
class RBottomNav extends StatelessWidget {
  const RBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  }) : assert(items.length == 3, 'RBottomNav is designed for three tabs');

  final List<RBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 60,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 6,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: BorderDirectional(
          top: BorderSide(color: colors.line, width: 2),
          start: BorderSide(color: colors.line, width: 2),
          end: BorderSide(color: colors.line, width: 2),
          bottom: BorderSide(color: colors.line, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.16),
            offset: const Offset(0, 10),
            blurRadius: 26,
          ),
        ],
      ),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == currentIndex,
                label: items[index].label,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      decoration: BoxDecoration(
                        color: index == currentIndex
                            ? colors.mintSoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                items[index].icon,
                                size: 18,
                                color: index == currentIndex
                                    ? colors.tealInk
                                    : colors.muted,
                              ),
                              if (items[index].showDot)
                                PositionedDirectional(
                                  top: -2,
                                  end: -4,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: colors.amber,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.surface,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            items[index].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              fontWeight: index == currentIndex
                                  ? FontWeight.w900
                                  : FontWeight.w800,
                              color: index == currentIndex
                                  ? colors.tealInk
                                  : colors.muted,
                              height: 1.1,
                            ),
                          ),
                        ],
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
