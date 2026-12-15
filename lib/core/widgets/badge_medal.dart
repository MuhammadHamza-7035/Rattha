import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Badge tiers. Tints are fixed in every theme.
enum BadgeTier { bronze, silver, gold, platinum, diamond }

/// One flat medal drawing per badge family (ids match `BadgeFamily.name`).
///
/// The SVGs are single-colour, so the medal is tinted here instead of shipping
/// five variants per family.
const badgeFamilyAssets = <String, String>{
  'streak': 'assets/svg/badge_streak.svg',
  'cardsReviewed': 'assets/svg/badge_cardsReviewed.svg',
  'cardsMastered': 'assets/svg/badge_xpEarned.svg',
  'goalsHit': 'assets/svg/badge_goalsHit.svg',
  'nightOwl': 'assets/svg/badge_nightOwl.svg',
  'earlyBird': 'assets/svg/badge_earlyBird.svg',
  'decksStudied': 'assets/svg/badge_decksCreated.svg',
  'timeInvested': 'assets/svg/badge_daysStudied.svg',
  'perfectSessions': 'assets/svg/badge_xpEarned.svg',
  'marathon': 'assets/svg/badge_streak.svg',
  'retention': 'assets/svg/badge_cardsReviewed.svg',
};

/// Returns the medal asset for [familyId], or null when the family is unknown.
String? badgeAssetFor(String familyId) => badgeFamilyAssets[familyId];

/// Tinted square medal used by the badge gallery and pop-ups.
class BadgeMedal extends StatelessWidget {
  const BadgeMedal({
    super.key,
    required this.tier,
    this.familyId,
    this.icon = Icons.emoji_events,
    this.size = 38,
  });

  final BadgeTier tier;

  /// Badge family id; when set, its medal SVG is used instead of [icon].
  final String? familyId;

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
    final asset = familyId == null ? null : badgeAssetFor(familyId!);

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
        child: asset == null
            ? Icon(icon, size: size * 0.48, color: colors.badgeInk)
            : Center(
                child: SvgPicture.asset(
                  asset,
                  width: size * 0.86,
                  height: size * 0.86,
                  colorFilter: ColorFilter.mode(
                    colors.badgeInk,
                    BlendMode.srcIn,
                  ),
                  excludeFromSemantics: true,
                ),
              ),
      ),
    );
  }
}
