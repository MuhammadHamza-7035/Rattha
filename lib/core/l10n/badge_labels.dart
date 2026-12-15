import 'package:rattha/l10n/app_localizations.dart';

/// Localized labels for the badge family / tier ids stored in `badges_earned`.
///
/// Core-level so both the study summary and the gamification pop-ups can use
/// the same strings without importing another feature's presentation layer.
String badgeFamilyLabel(AppLocalizations l10n, String familyId) {
  return switch (familyId) {
    'streak' => l10n.badgeFamilyStreak,
    'cardsReviewed' => l10n.badgeFamilyCardsReviewed,
    'cardsMastered' => l10n.badgeFamilyCardsMastered,
    'goalsHit' => l10n.badgeFamilyGoalsHit,
    'nightOwl' => l10n.badgeFamilyNightOwl,
    'earlyBird' => l10n.badgeFamilyEarlyBird,
    'decksStudied' => l10n.badgeFamilyDecksStudied,
    'timeInvested' => l10n.badgeFamilyTimeInvested,
    'perfectSessions' => l10n.badgeFamilyPerfectSessions,
    'marathon' => l10n.badgeFamilyMarathon,
    'retention' => l10n.badgeFamilyRetention,
    _ => familyId,
  };
}

String badgeTierLabel(AppLocalizations l10n, String tierId) {
  return switch (tierId) {
    'bronze' => l10n.badgeTierBronze,
    'silver' => l10n.badgeTierSilver,
    'gold' => l10n.badgeTierGold,
    'platinum' => l10n.badgeTierPlatinum,
    'diamond' => l10n.badgeTierDiamond,
    _ => tierId,
  };
}
