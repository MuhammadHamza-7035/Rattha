import 'package:flutter/widgets.dart';

/// Colour and geometry tokens for a single Rattha surface theme.
///
/// Values are copied verbatim from `design/01_theme_tokens.css`.
/// Widgets must never hard-code a colour: read tokens through
/// `Theme.of(context).extension<RattTokens>()` (or the `context.colors`
/// helper in `ratt_tokens.dart`).
@immutable
class AppColors {
  const AppColors({
    required this.page,
    required this.dotColor,
    required this.screen,
    required this.surface,
    required this.elevated,
    required this.ink,
    required this.muted,
    required this.line,
    required this.teal,
    required this.tealLip,
    required this.btnPrimaryInk,
    required this.mint,
    required this.mintLip,
    required this.mintSoft,
    required this.mintTint,
    required this.tealInk,
    required this.amber,
    required this.amberLip,
    required this.amberSoft,
    required this.amberInk,
    required this.onAmber,
    required this.danger,
    required this.dangerSoft,
    required this.dangerInk,
    required this.pillGoodInk,
    required this.bezel,
    required this.codeBackground,
    required this.codeInk,
    required this.codeLine,
    required this.codeKeyword,
    required this.codeFunction,
    required this.ansAgain,
    required this.ansAgainLip,
    required this.ansHard,
    required this.ansHardLip,
    required this.ansGood,
    required this.ansGoodLip,
    required this.ansEasy,
    required this.ansEasyLip,
    required this.streak,
    required this.streakGlow,
    required this.tierBronze,
    required this.tierSilver,
    required this.tierGold,
    required this.tierPlatinum,
    required this.tierDiamond,
    required this.badgeInk,
    required this.radius,
    required this.radiusSm,
    required this.cardShadow,
    required this.shadow,
  });

  // Surfaces.
  final Color page;
  final Color dotColor;
  final Color screen;
  final Color surface;
  final Color elevated;
  final Color ink;
  final Color muted;
  final Color line;
  final Color bezel;

  // Seed and accents.
  final Color teal;
  final Color tealLip;
  final Color btnPrimaryInk;
  final Color mint;
  final Color mintLip;
  final Color mintSoft;
  final Color mintTint;
  final Color tealInk;
  final Color amber;
  final Color amberLip;
  final Color amberSoft;
  final Color amberInk;
  final Color onAmber;
  final Color danger;
  final Color dangerSoft;
  final Color dangerInk;
  final Color pillGoodInk;

  // Fixed syntax colours for CodeBlock.
  final Color codeBackground;
  final Color codeInk;
  final Color codeLine;
  final Color codeKeyword;
  final Color codeFunction;

  // Fixed answer colours (never change with theme).
  final Color ansAgain;
  final Color ansAgainLip;
  final Color ansHard;
  final Color ansHardLip;
  final Color ansGood;
  final Color ansGoodLip;
  final Color ansEasy;
  final Color ansEasyLip;

  // Fixed streak colours (never change with theme).
  final Color streak;
  final Color streakGlow;

  // Fixed badge tiers (never change with theme).
  final Color tierBronze;
  final Color tierSilver;
  final Color tierGold;
  final Color tierPlatinum;
  final Color tierDiamond;
  final Color badgeInk;

  // Standardised two-tier geometry.
  final double radius;
  final double radiusSm;
  final List<BoxShadow> cardShadow;
  final List<BoxShadow> shadow;

  /// Material 3 seed shared by all three surface themes.
  static const tealSeed = Color(0xFF0F766E);
}

// Fixed semantic colours shared by every theme.
const _ansAgain = Color(0xFFEF4444);
const _ansAgainLip = Color(0xFFB91C1C);
const _ansHard = Color(0xFFEA580C);
const _ansHardLip = Color(0xFF9A3412);
const _ansGood = Color(0xFF22C55E);
const _ansGoodLip = Color(0xFF15803D);
const _ansEasy = Color(0xFF3B82F6);
const _ansEasyLip = Color(0xFF1D4ED8);
const _streak = Color(0xFFF97316);
const _streakGlow = Color(0xFFFB923C);
const _tierBronze = Color(0xFFCD7F32);
const _tierSilver = Color(0xFFC0C0C0);
const _tierGold = Color(0xFFFFD700);
const _tierPlatinum = Color(0xFF7DD3FC);
const _tierDiamond = Color(0xFF60A5FA);

const _codeBackground = Color(0xFF10191E);
const _codeInk = Color(0xFFE4F4F2);
const _codeLine = Color(0xFF23323A);
const _codeKeyword = Color(0xFF2DD4BF);
const _codeFunction = Color(0xFFFBBF24);

/// Warm Paper — the default light surface.
const paperColors = AppColors(
  page: Color(0xFFF5F2EB),
  dotColor: Color(0x240F766E),
  screen: Color(0xFFFAF8F5),
  surface: Color(0xFFFFFFFF),
  elevated: Color(0xFFEFECE6),
  ink: Color(0xFF1C1917),
  muted: Color(0xFF57534E),
  line: Color(0xFFE4DFD7),
  bezel: Color(0xFF1C1917),
  teal: Color(0xFF0F766E),
  tealLip: Color(0xFF094F4A),
  btnPrimaryInk: Color(0xFFFFFFFF),
  mint: Color(0xFF14B8A6),
  mintLip: Color(0xFF0D8A7C),
  mintSoft: Color(0xFFCCFBF1),
  mintTint: Color(0xFFF0FDFA),
  tealInk: Color(0xFF0B5D57),
  amber: Color(0xFFF59E0B),
  amberLip: Color(0xFFB45309),
  amberSoft: Color(0xFFFEF3C7),
  amberInk: Color(0xFF92400E),
  onAmber: Color(0xFF1F1400),
  danger: Color(0xFFEF4444),
  dangerSoft: Color(0xFFFEE2E2),
  dangerInk: Color(0xFF991B1B),
  pillGoodInk: Color(0xFF15803D),
  codeBackground: _codeBackground,
  codeInk: _codeInk,
  codeLine: _codeLine,
  codeKeyword: _codeKeyword,
  codeFunction: _codeFunction,
  ansAgain: _ansAgain,
  ansAgainLip: _ansAgainLip,
  ansHard: _ansHard,
  ansHardLip: _ansHardLip,
  ansGood: _ansGood,
  ansGoodLip: _ansGoodLip,
  ansEasy: _ansEasy,
  ansEasyLip: _ansEasyLip,
  streak: _streak,
  streakGlow: _streakGlow,
  tierBronze: _tierBronze,
  tierSilver: _tierSilver,
  tierGold: _tierGold,
  tierPlatinum: _tierPlatinum,
  tierDiamond: _tierDiamond,
  badgeInk: Color(0xFF141414),
  radius: 22,
  radiusSm: 14,
  cardShadow: [BoxShadow(color: Color(0x0F1C1917), offset: Offset(0, 3))],
  shadow: [
    BoxShadow(color: Color(0x211C1917), offset: Offset(0, 22), blurRadius: 50),
  ],
);

/// Matcha Slate — the dark surface.
const slateColors = AppColors(
  page: Color(0xFF0D1114),
  dotColor: Color(0x172DD4BF),
  screen: Color(0xFF12171A),
  surface: Color(0xFF1B2226),
  elevated: Color(0xFF252E34),
  ink: Color(0xFFF1F5F9),
  muted: Color(0xFF94A3B8),
  line: Color(0xFF2F3B42),
  bezel: Color(0xFF090C0E),
  teal: Color(0xFF14B8A6),
  tealLip: Color(0xFF0D7A6E),
  btnPrimaryInk: Color(0xFFFFFFFF),
  mint: Color(0xFF2DD4BF),
  mintLip: Color(0xFF0F766E),
  mintSoft: Color(0x2E14B8A6),
  mintTint: Color(0x1A14B8A6),
  tealInk: Color(0xFF5EEAD4),
  amber: Color(0xFFF59E0B),
  amberLip: Color(0xFFB45309),
  amberSoft: Color(0x2EF59E0B),
  amberInk: Color(0xFFFCD34D),
  onAmber: Color(0xFF1F1400),
  danger: Color(0xFFEF4444),
  dangerSoft: Color(0x33EF4444),
  dangerInk: Color(0xFFFCA5A5),
  pillGoodInk: Color(0xFF4ADE80),
  codeBackground: _codeBackground,
  codeInk: _codeInk,
  codeLine: _codeLine,
  codeKeyword: _codeKeyword,
  codeFunction: _codeFunction,
  ansAgain: _ansAgain,
  ansAgainLip: _ansAgainLip,
  ansHard: _ansHard,
  ansHardLip: _ansHardLip,
  ansGood: _ansGood,
  ansGoodLip: _ansGoodLip,
  ansEasy: _ansEasy,
  ansEasyLip: _ansEasyLip,
  streak: _streak,
  streakGlow: _streakGlow,
  tierBronze: _tierBronze,
  tierSilver: _tierSilver,
  tierGold: _tierGold,
  tierPlatinum: _tierPlatinum,
  tierDiamond: _tierDiamond,
  badgeInk: Color(0xFF141414),
  radius: 22,
  radiusSm: 14,
  cardShadow: [BoxShadow(color: Color(0x52000000), offset: Offset(0, 3))],
  shadow: [
    BoxShadow(color: Color(0x94000000), offset: Offset(0, 26), blurRadius: 56),
  ],
);

/// Sepia Ink — the warm reading preset.
const sepiaColors = AppColors(
  page: Color(0xFFEAE0C8),
  dotColor: Color(0x2192400E),
  screen: Color(0xFFF4ECD8),
  surface: Color(0xFFFBF6EA),
  elevated: Color(0xFFE6DBC2),
  ink: Color(0xFF2B211B),
  muted: Color(0xFF6B584C),
  line: Color(0xFFD6C7A9),
  bezel: Color(0xFF2B211B),
  teal: Color(0xFF0F766E),
  tealLip: Color(0xFF094F4A),
  btnPrimaryInk: Color(0xFFFFFFFF),
  mint: Color(0xFF14B8A6),
  mintLip: Color(0xFF0D8A7C),
  mintSoft: Color(0xFFD7EFE9),
  mintTint: Color(0xFFECF7F4),
  tealInk: Color(0xFF0B5D57),
  amber: Color(0xFFD97706),
  amberLip: Color(0xFF92400E),
  amberSoft: Color(0xFFFDE68A),
  amberInk: Color(0xFF78350F),
  onAmber: Color(0xFF1F1400),
  danger: Color(0xFFEF4444),
  dangerSoft: Color(0xFFFADBD8),
  dangerInk: Color(0xFF922B21),
  pillGoodInk: Color(0xFF15803D),
  codeBackground: _codeBackground,
  codeInk: _codeInk,
  codeLine: _codeLine,
  codeKeyword: _codeKeyword,
  codeFunction: _codeFunction,
  ansAgain: _ansAgain,
  ansAgainLip: _ansAgainLip,
  ansHard: _ansHard,
  ansHardLip: _ansHardLip,
  ansGood: _ansGood,
  ansGoodLip: _ansGoodLip,
  ansEasy: _ansEasy,
  ansEasyLip: _ansEasyLip,
  streak: _streak,
  streakGlow: _streakGlow,
  tierBronze: _tierBronze,
  tierSilver: _tierSilver,
  tierGold: _tierGold,
  tierPlatinum: _tierPlatinum,
  tierDiamond: _tierDiamond,
  badgeInk: Color(0xFF141414),
  radius: 22,
  radiusSm: 14,
  cardShadow: [BoxShadow(color: Color(0x142B211B), offset: Offset(0, 3))],
  shadow: [
    BoxShadow(color: Color(0x292B211B), offset: Offset(0, 22), blurRadius: 50),
  ],
);

/// Linearly interpolates two palettes. Used by `RattTokens.lerp`.
AppColors lerpAppColors(AppColors a, AppColors b, double t) {
  Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
  return AppColors(
    page: mix(a.page, b.page),
    dotColor: mix(a.dotColor, b.dotColor),
    screen: mix(a.screen, b.screen),
    surface: mix(a.surface, b.surface),
    elevated: mix(a.elevated, b.elevated),
    ink: mix(a.ink, b.ink),
    muted: mix(a.muted, b.muted),
    line: mix(a.line, b.line),
    bezel: mix(a.bezel, b.bezel),
    teal: mix(a.teal, b.teal),
    tealLip: mix(a.tealLip, b.tealLip),
    btnPrimaryInk: mix(a.btnPrimaryInk, b.btnPrimaryInk),
    mint: mix(a.mint, b.mint),
    mintLip: mix(a.mintLip, b.mintLip),
    mintSoft: mix(a.mintSoft, b.mintSoft),
    mintTint: mix(a.mintTint, b.mintTint),
    tealInk: mix(a.tealInk, b.tealInk),
    amber: mix(a.amber, b.amber),
    amberLip: mix(a.amberLip, b.amberLip),
    amberSoft: mix(a.amberSoft, b.amberSoft),
    amberInk: mix(a.amberInk, b.amberInk),
    onAmber: mix(a.onAmber, b.onAmber),
    danger: mix(a.danger, b.danger),
    dangerSoft: mix(a.dangerSoft, b.dangerSoft),
    dangerInk: mix(a.dangerInk, b.dangerInk),
    pillGoodInk: mix(a.pillGoodInk, b.pillGoodInk),
    codeBackground: mix(a.codeBackground, b.codeBackground),
    codeInk: mix(a.codeInk, b.codeInk),
    codeLine: mix(a.codeLine, b.codeLine),
    codeKeyword: mix(a.codeKeyword, b.codeKeyword),
    codeFunction: mix(a.codeFunction, b.codeFunction),
    ansAgain: mix(a.ansAgain, b.ansAgain),
    ansAgainLip: mix(a.ansAgainLip, b.ansAgainLip),
    ansHard: mix(a.ansHard, b.ansHard),
    ansHardLip: mix(a.ansHardLip, b.ansHardLip),
    ansGood: mix(a.ansGood, b.ansGood),
    ansGoodLip: mix(a.ansGoodLip, b.ansGoodLip),
    ansEasy: mix(a.ansEasy, b.ansEasy),
    ansEasyLip: mix(a.ansEasyLip, b.ansEasyLip),
    streak: mix(a.streak, b.streak),
    streakGlow: mix(a.streakGlow, b.streakGlow),
    tierBronze: mix(a.tierBronze, b.tierBronze),
    tierSilver: mix(a.tierSilver, b.tierSilver),
    tierGold: mix(a.tierGold, b.tierGold),
    tierPlatinum: mix(a.tierPlatinum, b.tierPlatinum),
    tierDiamond: mix(a.tierDiamond, b.tierDiamond),
    badgeInk: mix(a.badgeInk, b.badgeInk),
    radius: a.radius + (b.radius - a.radius) * t,
    radiusSm: a.radiusSm + (b.radiusSm - a.radiusSm) * t,
    cardShadow: BoxShadow.lerpList(a.cardShadow, b.cardShadow, t) ?? const [],
    shadow: BoxShadow.lerpList(a.shadow, b.shadow, t) ?? const [],
  );
}
