// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Rattha';

  @override
  String get tagline => 'Learn fast. Remember forever.';

  @override
  String get themeSystem => 'System';

  @override
  String get themePaper => 'Paper';

  @override
  String get themeSlate => 'Slate';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get ratingAgain => 'Again';

  @override
  String get ratingHard => 'Hard';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingEasy => 'Easy';

  @override
  String get welcomeBadge => 'SPACED REPETITION';

  @override
  String get welcomeTitle => 'Turn notes into lasting memory.';

  @override
  String get welcomeSubtitle =>
      'Import Markdown decks, study completely offline, and keep your daily streak alive.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithEmail => 'Continue with Email';

  @override
  String get skipForNow => 'Skip for now (Guest mode)';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get notificationTitle => 'Keep your streak alive';

  @override
  String notificationBody(String time) {
    return 'A gentle $time nudge when cards are due—never spammy, and customizable anytime.';
  }

  @override
  String get enableReminders => 'Enable reminders';

  @override
  String get notNow => 'Not now';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLeaderboard => 'Leaderboard';

  @override
  String get tabProfile => 'Profile';
}
