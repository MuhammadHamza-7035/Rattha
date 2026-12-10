import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Colour roles for [RPill].
enum RPillKind { due, newCard, learning, amber, good, muted }

/// Small status pill (due / new / learning / amber / good / muted).
class RPill extends StatelessWidget {
  const RPill({
    super.key,
    required this.label,
    this.kind = RPillKind.due,
    this.icon,
  });

  final String label;
  final RPillKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    late final Color background;
    late final Color foreground;
    switch (kind) {
      case RPillKind.due:
        background = colors.mintSoft;
        foreground = colors.tealInk;
      case RPillKind.newCard:
        background = colors.ansEasy.withValues(alpha: 0.16);
        foreground = colors.ansEasy;
      case RPillKind.learning:
        background = colors.ansHard.withValues(alpha: 0.16);
        foreground = colors.ansHard;
      case RPillKind.amber:
        background = colors.amberSoft;
        foreground = colors.amberInk;
      case RPillKind.good:
        background = colors.ansGood.withValues(alpha: 0.16);
        foreground = colors.pillGoodInk;
      case RPillKind.muted:
        background = colors.elevated;
        foreground = colors.muted;
    }

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 9,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: foreground,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
