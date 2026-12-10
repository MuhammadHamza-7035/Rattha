import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The application name shown in the UI and launcher.
  ///
  /// In en, this message translates to:
  /// **'Rattha'**
  String get appName;

  /// Marketing tagline shown on onboarding and auth screens.
  ///
  /// In en, this message translates to:
  /// **'Learn fast. Remember forever.'**
  String get tagline;

  /// Theme option that follows the device light/dark setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Warm Paper light surface theme.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get themePaper;

  /// Matcha Slate dark surface theme.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get themeSlate;

  /// Sepia Ink reading surface theme.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// FSRS rating button label: repeat soon.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get ratingAgain;

  /// FSRS rating button label: difficult.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get ratingHard;

  /// FSRS rating button label: normal recall.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingGood;

  /// FSRS rating button label: easy recall.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get ratingEasy;

  /// Amber pill above the welcome title.
  ///
  /// In en, this message translates to:
  /// **'SPACED REPETITION'**
  String get welcomeBadge;

  /// Welcome screen headline.
  ///
  /// In en, this message translates to:
  /// **'Turn notes into lasting memory.'**
  String get welcomeTitle;

  /// Welcome screen supporting text.
  ///
  /// In en, this message translates to:
  /// **'Import Markdown decks, study completely offline, and keep your daily streak alive.'**
  String get welcomeSubtitle;

  /// Google sign-in button on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Email sign-in button on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// Text button that enters guest mode without an account.
  ///
  /// In en, this message translates to:
  /// **'Skip for now (Guest mode)'**
  String get skipForNow;

  /// Snack bar shown for features wired in a later milestone.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// Headline of the notification-permission screen.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak alive'**
  String get notificationTitle;

  /// Explains the daily reminder before the system prompt.
  ///
  /// In en, this message translates to:
  /// **'A gentle {time} nudge when cards are due—never spammy, and customizable anytime.'**
  String notificationBody(String time);

  /// Requests the Android notification permission.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders'**
  String get enableReminders;

  /// Skips the notification permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Bottom navigation label for the Home tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom navigation label for the Leaderboard tab.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get tabLeaderboard;

  /// Bottom navigation label for the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
