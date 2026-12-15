import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Fixed-orange streak flame with an optional day count.
class StreakFlame extends StatelessWidget {
  const StreakFlame({
    super.key,
    this.count,
    this.size = 22,
    this.showGlow = true,
    this.semanticLabel,
  });

  final int? count;
  final double size;
  final bool showGlow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final fallbackLabel = count == null
        ? l10n.streakSemanticLabel
        : l10n.streakSemanticDays(count!);

    return Semantics(
      label: semanticLabel ?? fallbackLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size + 10,
            height: size + 10,
            alignment: Alignment.center,
            decoration: showGlow
                ? BoxDecoration(
                    color: colors.streakGlow.withValues(alpha: 0.20),
                    shape: BoxShape.circle,
                  )
                : null,
            child: Icon(
              Icons.local_fire_department,
              size: size,
              color: colors.streak,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: colors.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
