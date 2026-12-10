import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Built-in avatar ids, in showcase order.
const rAvatarIds = <String>[
  'owl',
  'fox',
  'cat',
  'bot',
  'star',
  'sprout',
  'rocket',
  'octo',
  'panda',
  'bolt',
  'book',
  'crown',
];

/// Maps an avatar id to its bundled SVG.
const rAvatarAssets = <String, String>{
  'owl': 'assets/svg/av_owl.svg',
  'fox': 'assets/svg/av_fox.svg',
  'cat': 'assets/svg/av_cat.svg',
  'bot': 'assets/svg/av_bot.svg',
  'star': 'assets/svg/av_star.svg',
  'sprout': 'assets/svg/av_sprout.svg',
  'rocket': 'assets/svg/av_rocket.svg',
  'octo': 'assets/svg/av_octo.svg',
  'panda': 'assets/svg/av_panda.svg',
  'bolt': 'assets/svg/av_bolt.svg',
  'book': 'assets/svg/av_book.svg',
  'crown': 'assets/svg/av_crown.svg',
};

/// Rounded built-in avatar rendered from `assets/svg/av_<id>.svg`.
class RAvatar extends StatelessWidget {
  const RAvatar({
    super.key,
    this.avatarId = 'owl',
    this.size = 40,
    this.selected = false,
    this.onTap,
    this.semanticLabel,
  });

  final String avatarId;
  final double size;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final asset = rAvatarAssets[avatarId] ?? rAvatarAssets['owl']!;
    final radius = size * 0.35;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? colors.amberSoft : colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: selected ? colors.amber : colors.line,
          width: 2,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colors.amber.withValues(alpha: 0.30),
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 2),
        child: SvgPicture.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          semanticsLabel: semanticLabel ?? avatarId,
        ),
      ),
    );

    if (onTap == null) {
      return box;
    }

    final hitSize = size < 48 ? 48.0 : size;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? avatarId,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: hitSize,
          height: hitSize,
          child: Center(child: box),
        ),
      ),
    );
  }
}
