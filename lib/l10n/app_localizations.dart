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

  /// Home greeting before noon.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// Home greeting between noon and 17:00.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// Home greeting after 17:00.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// Shown instead of a name for guests or when no profile name exists yet.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get homeGreetingPlaceholderName;

  /// Level pill next to the name on Home.
  ///
  /// In en, this message translates to:
  /// **'Lvl {level}'**
  String homeLevelPill(int level);

  /// XP earned inside the current level, both numbers already formatted.
  ///
  /// In en, this message translates to:
  /// **'{xp} / {target} XP'**
  String homeXpOfLevel(String xp, String target);

  /// XP still needed before the next level.
  ///
  /// In en, this message translates to:
  /// **'{remaining} to Lvl {nextLevel}'**
  String homeXpToNextLevel(int remaining, int nextLevel);

  /// Small eyebrow above the daily goal ring.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get homeDailyLabel;

  /// Label of the daily goal ring.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get homeGoalLabel;

  /// Headline of the guest banner that replaces the XP card.
  ///
  /// In en, this message translates to:
  /// **'Guest mode'**
  String get homeGuestTitle;

  /// Explains what signing in unlocks.
  ///
  /// In en, this message translates to:
  /// **'Sign in to unlock XP & leaderboards'**
  String get homeGuestBody;

  /// Opens the welcome screen from the guest banner.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get homeGuestSignIn;

  /// Primary action of the Home tab with the total due count.
  ///
  /// In en, this message translates to:
  /// **'Study all due ({count})'**
  String homeStudyAllDue(int count);

  /// Header above the deck tree on Home.
  ///
  /// In en, this message translates to:
  /// **'Your Decks'**
  String get homeYourDecks;

  /// Legend for the three pills on every deck row.
  ///
  /// In en, this message translates to:
  /// **'Due · New · Learn'**
  String get homeCountsLegend;

  /// Spoken prefix of the due-count pill.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get homeDuePill;

  /// Accessibility label for the new-count pill.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get homeNewPill;

  /// Accessibility label for the learning-count pill.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get homeLearningPill;

  /// Accessibility label of the collapsed deck chevron.
  ///
  /// In en, this message translates to:
  /// **'Expand deck'**
  String get homeExpandDeck;

  /// Accessibility label of the expanded deck chevron.
  ///
  /// In en, this message translates to:
  /// **'Collapse deck'**
  String get homeCollapseDeck;

  /// First-run empty state headline on Home.
  ///
  /// In en, this message translates to:
  /// **'No decks yet!'**
  String get homeEmptyTitle;

  /// First-run empty state supporting text.
  ///
  /// In en, this message translates to:
  /// **'Paste AI-generated Q&A notes or import a .md file to build your first deck in seconds.'**
  String get homeEmptyBody;

  /// Call to action of the first-run empty state.
  ///
  /// In en, this message translates to:
  /// **'Import your first Markdown deck'**
  String get homeImportFirstDeck;

  /// Tooltip of the import floating action button on Home.
  ///
  /// In en, this message translates to:
  /// **'Import Markdown'**
  String get homeImportTooltip;

  /// Screen 08 title of the import flow.
  ///
  /// In en, this message translates to:
  /// **'Import Cards'**
  String get importTitle;

  /// Headline of the highlighted card on screen 08.
  ///
  /// In en, this message translates to:
  /// **'✨ Magic Markdown Import'**
  String get importMagicTitle;

  /// Explains the AI-assisted Markdown import on screen 08.
  ///
  /// In en, this message translates to:
  /// **'Copy our prompt, feed it to any AI with your lecture notes, and bring the Markdown back here.'**
  String get importMagicBody;

  /// Copies the AI prompt for the Markdown format to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy Prompt'**
  String get importCopyPrompt;

  /// Confirmation snack bar after copying the AI prompt.
  ///
  /// In en, this message translates to:
  /// **'Prompt copied to clipboard'**
  String get importPromptCopied;

  /// First step of the 3-step import guide.
  ///
  /// In en, this message translates to:
  /// **'Copy the Rattha AI prompt'**
  String get importStep1;

  /// Second step of the 3-step import guide.
  ///
  /// In en, this message translates to:
  /// **'Generate Markdown Q&A cards'**
  String get importStep2;

  /// Third step of the 3-step import guide.
  ///
  /// In en, this message translates to:
  /// **'Paste text or pick a .md file'**
  String get importStep3;

  /// Secondary action on screen 08 that opens the paste / pick file screen.
  ///
  /// In en, this message translates to:
  /// **'Go to Paste / Pick File'**
  String get importGoToPaste;

  /// Screen 09 title.
  ///
  /// In en, this message translates to:
  /// **'Paste or Pick File'**
  String get importPasteTitle;

  /// Reads Markdown from the clipboard into the import text box.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get importPaste;

  /// Shown when the clipboard has no text to paste.
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste—the clipboard is empty.'**
  String get importClipboardEmpty;

  /// Inline reminder on screen 09 above the Markdown editor.
  ///
  /// In en, this message translates to:
  /// **'Need an AI prompt?'**
  String get importPasteHintTitle;

  /// Explains what the copied prompt produces.
  ///
  /// In en, this message translates to:
  /// **'Format notes into Q:/A: cards'**
  String get importPasteHintBody;

  /// Placeholder for the Markdown input box on screen 09.
  ///
  /// In en, this message translates to:
  /// **'Paste or type Markdown here'**
  String get importMarkdownHint;

  /// Divider between the paste box and the file picker.
  ///
  /// In en, this message translates to:
  /// **'— OR —'**
  String get importOr;

  /// Button label for browsing device storage for a Markdown file.
  ///
  /// In en, this message translates to:
  /// **'Pick a .md file'**
  String get importPickFile;

  /// Supporting text under the file picker.
  ///
  /// In en, this message translates to:
  /// **'Tap to browse device storage'**
  String get importPickFileBody;

  /// Parses the Markdown and opens the import preview.
  ///
  /// In en, this message translates to:
  /// **'Preview Import'**
  String get importPreviewAction;

  /// Shown when the user asks for a preview without any Markdown.
  ///
  /// In en, this message translates to:
  /// **'Paste some Markdown first.'**
  String get importNothingToImport;

  /// Shown when the picked file cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not read that file. Try another .md file.'**
  String get importFileReadError;

  /// Screen 10 title.
  ///
  /// In en, this message translates to:
  /// **'Import Preview'**
  String get importPreviewTitle;

  /// Label of the editable deck name on the preview screen.
  ///
  /// In en, this message translates to:
  /// **'Deck Name'**
  String get importDeckName;

  /// Pill showing that the deck name came from the top Markdown heading.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled'**
  String get importDeckNameAutoFilled;

  /// Pill with the number of valid cards in the preview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card OK} other{{count} cards OK}}'**
  String importCardsOkCount(num count);

  /// Pill with the number of cards that need fixing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 needs fixing} other{{count} need fixing}}'**
  String importCardsNeedFixing(num count);

  /// Row telling how many duplicate cards will be skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 duplicate found} other{{count} duplicates found}}'**
  String importDuplicatesFound(num count);

  /// Opens the list of duplicate cards.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get importView;

  /// Opens the fix-card screen for a flagged card.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get importEdit;

  /// Removes a flagged card from the import.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get importDelete;

  /// Ignores cards that still need fixing.
  ///
  /// In en, this message translates to:
  /// **'Skip bad cards'**
  String get importSkipBad;

  /// Label shown when bad cards will be skipped on import.
  ///
  /// In en, this message translates to:
  /// **'Skipping bad cards'**
  String get importSkipBadEnabled;

  /// Commits the preview and creates the deck.
  ///
  /// In en, this message translates to:
  /// **'Create Deck'**
  String get importCreateDeck;

  /// Validation message when bad cards would block the import.
  ///
  /// In en, this message translates to:
  /// **'Fix or delete the bad cards, or skip them before creating.'**
  String get importFixOrDeleteBad;

  /// Generic error shown when the import could not be committed.
  ///
  /// In en, this message translates to:
  /// **'Import failed. Please try again.'**
  String get importCommitFailed;

  /// Header of a flagged card in the preview.
  ///
  /// In en, this message translates to:
  /// **'Card #{number} · {issue}'**
  String importCardIssueHeader(int number, String issue);

  /// Short reason for a flagged card with an empty answer.
  ///
  /// In en, this message translates to:
  /// **'Missing answer'**
  String get importIssueAnswerEmpty;

  /// Short reason for a flagged card with an empty question.
  ///
  /// In en, this message translates to:
  /// **'Missing question'**
  String get importIssueQuestionEmpty;

  /// Short reason for a flagged card with an unclosed code fence.
  ///
  /// In en, this message translates to:
  /// **'Unclosed code block'**
  String get importIssueFenceOpen;

  /// Short reason for a card that duplicates another card.
  ///
  /// In en, this message translates to:
  /// **'Duplicate question'**
  String get importIssueDuplicate;

  /// Fallback reason when a flagged card issue is unknown.
  ///
  /// In en, this message translates to:
  /// **'Needs fixing'**
  String get importIssueGeneric;

  /// Question preview of a flagged card.
  ///
  /// In en, this message translates to:
  /// **'Q: {question}'**
  String importQuestionPrefix(String question);

  /// Screen 11 title.
  ///
  /// In en, this message translates to:
  /// **'Fix Card #{number}'**
  String importFixCardTitle(int number);

  /// Label above the reason why a card needs fixing.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get importIssueLabel;

  /// Form label for the card question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get importQuestionLabel;

  /// Form label for the card answer.
  ///
  /// In en, this message translates to:
  /// **'Answer (Markdown)'**
  String get importAnswerLabel;

  /// Placeholder for an empty answer field.
  ///
  /// In en, this message translates to:
  /// **'Type answer here...'**
  String get importAnswerHint;

  /// Form label for the optional hint field.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get importHintLabel;

  /// Form label for the optional source field.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get importSourceLabel;

  /// Form label for the comma-separated tags field.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get importTagsLabel;

  /// Helper text explaining the tags field format.
  ///
  /// In en, this message translates to:
  /// **'Comma separated'**
  String get importTagsHelper;

  /// Saves the flagged card edits and returns to the preview.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get importSaveCard;

  /// Validation error when the fixed card has no question.
  ///
  /// In en, this message translates to:
  /// **'Question can\'t be empty.'**
  String get importQuestionRequired;

  /// Validation error when the fixed card has no answer.
  ///
  /// In en, this message translates to:
  /// **'Answer can\'t be empty.'**
  String get importAnswerRequired;

  /// Shown when the fix-card screen is opened without a card.
  ///
  /// In en, this message translates to:
  /// **'Card not found.'**
  String get importCardNotFound;

  /// Pill on the name-your-deck dialog.
  ///
  /// In en, this message translates to:
  /// **'No # heading found'**
  String get importNameDeckBadge;

  /// Screen 12 dialog title.
  ///
  /// In en, this message translates to:
  /// **'Name your deck'**
  String get importNameDeckTitle;

  /// Explains why the name-your-deck dialog appeared.
  ///
  /// In en, this message translates to:
  /// **'Your Markdown had no top heading. Give this deck a memorable name.'**
  String get importNameDeckBody;

  /// Label of the deck name field in the dialog.
  ///
  /// In en, this message translates to:
  /// **'Deck name'**
  String get importDeckNameLabel;

  /// Dismisses a dialog without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get importCancel;

  /// Confirms the deck name in the dialog.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get importContinue;

  /// Validation error for an empty deck name.
  ///
  /// In en, this message translates to:
  /// **'Enter a deck name.'**
  String get importDeckNameRequired;

  /// Screen 13 dialog title naming the conflicting deck.
  ///
  /// In en, this message translates to:
  /// **'\"{deckName}\" already exists'**
  String importSameNameTitle(String deckName);

  /// Explains that the same-name decision applies to the whole import.
  ///
  /// In en, this message translates to:
  /// **'Asked once for the whole import.'**
  String get importSameNameBody;

  /// Same-name choice: keep the existing deck and add new cards.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get importMerge;

  /// Explains the Merge choice.
  ///
  /// In en, this message translates to:
  /// **'Keep progress and add new cards.'**
  String get importMergeBody;

  /// Same-name choice: overwrite the existing deck.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get importReplace;

  /// Explains the Replace choice.
  ///
  /// In en, this message translates to:
  /// **'Overwrites existing deck & review history.'**
  String get importReplaceBody;

  /// Warning pill on the Replace choice.
  ///
  /// In en, this message translates to:
  /// **'Loses progress'**
  String get importLosesProgress;

  /// Same-name choice: import as a numbered copy.
  ///
  /// In en, this message translates to:
  /// **'Create copy'**
  String get importCreateCopy;

  /// Explains the Create copy choice.
  ///
  /// In en, this message translates to:
  /// **'Import as \"{deckName} (2)\".'**
  String importCreateCopyBody(String deckName);

  /// Commits the picked same-name decision.
  ///
  /// In en, this message translates to:
  /// **'Confirm choice'**
  String get importConfirmChoice;

  /// Title of the sheet listing duplicate cards.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get importDuplicatesTitle;

  /// Explains that duplicate cards are not imported.
  ///
  /// In en, this message translates to:
  /// **'These cards are skipped by default.'**
  String get importDuplicatesBody;

  /// Screen 14 headline after a successful import.
  ///
  /// In en, this message translates to:
  /// **'Deck ready to roll! 🎉'**
  String get importSuccessTitle;

  /// Success pill with the number of imported cards.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card added} other{{count} cards added}}'**
  String importCardsAdded(num count);

  /// Success pill with the number of sub-decks that were created.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sub-deck} other{{count} sub-decks}}'**
  String importSubDecks(num count);

  /// Success pill with the number of skipped duplicates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dupe skipped} other{{count} dupes skipped}}'**
  String importDuplicatesSkipped(num count);

  /// Starts a study session for the freshly imported deck.
  ///
  /// In en, this message translates to:
  /// **'Study now'**
  String get importStudyNow;

  /// Leaves the import flow and returns to the Home tab.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get importBackToHome;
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
