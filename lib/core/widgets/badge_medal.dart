import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Badge tiers. Tints are fixed in every theme.
enum BadgeTier { bronze, silver, gold, platinum, diamond }

/// Tinted square medal used by the badge gallery and pop-ups.
class BadgeMedal extends StatelessWidget {
  const BadgeMedal({
    super.key,
    required this.tier,
    this.icon = Icons.emoji_events,
    this.size = 38,
  });

  final BadgeTier tier;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = switch (tier) {
      BadgeTier.bronze => colors.tierBronze,
      BadgeTier.silver => colors.tierSilver,
      BadgeTier.gold => colors.tierGold,
      BadgeTier.platinum => colors.tierPlatinum,
      BadgeTier.diamond => colors.tierDiamond,
    };

    return Semantics(
      label: tier.name,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colors.badgeInk.withValues(alpha: 0.14),
            width: 2,
          ),
        ),
        child: Icon(icon, size: size * 0.48, color: colors.badgeInk),
      ),
    );
  }
}
