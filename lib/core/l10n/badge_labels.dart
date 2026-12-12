import 'package:rattha/l10n/app_localizations.dart';

/// Localized labels for the badge family / tier ids stored in `badges_earned`.
///
/// Core-level so both the study summary and the gamification pop-ups can use
/// the same strings without importing another feature's presentation layer.
String badgeFamilyLabel(AppLocalizations l10n, String familyId) {
  return switch (familyId) {
    'streak' => l10n.badgeFamilyStreak,
    'decksCreated' => l10n.badgeFamilyDecksCreated,
    'goalsHit' => l10n.badgeFamilyGoalsHit,
    'nightOwl' => l10n.badgeFamilyNightOwl,
    'cardsReviewed' => l10n.badgeFamilyCardsReviewed,
    'xpEarned' => l10n.badgeFamilyXpEarned,
    'daysStudied' => l10n.badgeFamilyDaysStudied,
    'earlyBird' => l10n.badgeFamilyEarlyBird,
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
