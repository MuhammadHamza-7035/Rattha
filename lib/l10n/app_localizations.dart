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

  /// Secondary action that starts a 5-card mini-session across all decks.
  ///
  /// In en, this message translates to:
  /// **'Quick 5'**
  String get homeQuick5;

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

  /// Dismisses a confirmation sheet without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Primary action of Deck Detail with the number of cards to study today.
  ///
  /// In en, this message translates to:
  /// **'Study ({count})'**
  String deckStudy(int count);

  /// Deck Detail action label when nothing is due or new.
  ///
  /// In en, this message translates to:
  /// **'Study anyway'**
  String get deckStudyAnyway;

  /// Due-count pill on Deck Detail.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String deckDuePill(int count);

  /// New-count pill on Deck Detail.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String deckNewPill(int count);

  /// Learning-count pill on Deck Detail.
  ///
  /// In en, this message translates to:
  /// **'{count} learning'**
  String deckLearningPill(int count);

  /// Placeholder of the card search field on Deck Detail.
  ///
  /// In en, this message translates to:
  /// **'Search cards...'**
  String get deckSearchHint;

  /// Tag filter chip that clears the tag selection.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get deckTagAll;

  /// Pill marking a card that belongs to a reversed note pair.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get deckBadgeReversed;

  /// Pill marking a suspended card.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get deckBadgeSuspended;

  /// Shown when search and tag filters hide every card.
  ///
  /// In en, this message translates to:
  /// **'No cards match your search.'**
  String get deckEmptyCards;

  /// Shown when a deck has no cards at all.
  ///
  /// In en, this message translates to:
  /// **'This deck has no cards yet.'**
  String get deckNoCards;

  /// Shown when a deck screen opens without a valid deck.
  ///
  /// In en, this message translates to:
  /// **'Deck not found.'**
  String get deckNotFound;

  /// Accessibility label of the settings icon on Deck Detail.
  ///
  /// In en, this message translates to:
  /// **'Deck Settings'**
  String get deckSettingsTooltip;

  /// Accessibility label of the delete icon on Deck Detail.
  ///
  /// In en, this message translates to:
  /// **'Delete Deck'**
  String get deckDeleteTooltip;

  /// Danger pill at the top of the delete-deck sheet.
  ///
  /// In en, this message translates to:
  /// **'DESTRUCTIVE ACTION'**
  String get deckDeleteDestructive;

  /// Title of the delete-deck confirmation sheet.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deckDeleteTitle(String name);

  /// Warns that deleting a deck loses review progress.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes all {count} cards and spaced-repetition history in this deck.'**
  String deckDeleteBody(int count);

  /// Confirms the deck deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete deck'**
  String get deckDeleteConfirm;

  /// Screen 17 title.
  ///
  /// In en, this message translates to:
  /// **'Deck Settings'**
  String get deckSettingsTitle;

  /// Shown when a sub-deck uses its parent's settings.
  ///
  /// In en, this message translates to:
  /// **'Inherited from {parent}'**
  String deckSettingsInherited(String parent);

  /// Inherited label when the parent deck name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Inherited from parent'**
  String get deckSettingsInheritedFallback;

  /// Shown for a top-level deck without custom settings.
  ///
  /// In en, this message translates to:
  /// **'Using app defaults'**
  String get deckSettingsDefaults;

  /// Explains the app-defaults state on Deck Settings.
  ///
  /// In en, this message translates to:
  /// **'No parent deck sets these values yet.'**
  String get deckSettingsDefaultsBody;

  /// Explains what editing an inherited deck does.
  ///
  /// In en, this message translates to:
  /// **'Changes here create custom settings for this deck.'**
  String get deckSettingsInheritedBody;

  /// Shown when the deck overrides its parent settings.
  ///
  /// In en, this message translates to:
  /// **'Custom settings'**
  String get deckSettingsCustom;

  /// Explains the custom-settings state on Deck Settings.
  ///
  /// In en, this message translates to:
  /// **'This deck overrides its parent.'**
  String get deckSettingsCustomBody;

  /// Creates custom settings for this deck.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get deckSettingsCustomize;

  /// Deck Settings row label.
  ///
  /// In en, this message translates to:
  /// **'New cards / day'**
  String get deckSettingsNewPerDay;

  /// Deck Settings row label.
  ///
  /// In en, this message translates to:
  /// **'Max reviews / day'**
  String get deckSettingsMaxReviews;

  /// Deck Settings row label.
  ///
  /// In en, this message translates to:
  /// **'Shuffle new cards'**
  String get deckSettingsShuffleNew;

  /// Deck Settings row label.
  ///
  /// In en, this message translates to:
  /// **'Shuffle reviews'**
  String get deckSettingsShuffleReviews;

  /// Deck Settings slider label.
  ///
  /// In en, this message translates to:
  /// **'Target retention'**
  String get deckSettingsRetention;

  /// Percentage value shown for a deck's target retention.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String deckRetentionPercent(int value);

  /// Screen 16 title.
  ///
  /// In en, this message translates to:
  /// **'Edit Card'**
  String get cardEditTitle;

  /// Bold prefix of the reversed-pair info card.
  ///
  /// In en, this message translates to:
  /// **'Reversed Pair:'**
  String get cardEditReversedLabel;

  /// Explains that a reversed note keeps both cards in sync.
  ///
  /// In en, this message translates to:
  /// **'Editing updates both sides of this note.'**
  String get cardEditReversedInfo;

  /// Validation error for an empty question on the card editor.
  ///
  /// In en, this message translates to:
  /// **'Question can\'t be empty.'**
  String get cardQuestionRequired;

  /// Validation error for an empty answer on the card editor.
  ///
  /// In en, this message translates to:
  /// **'Answer can\'t be empty.'**
  String get cardAnswerRequired;

  /// Saves card edits.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardEditSave;

  /// Form label for the card question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get cardEditQuestionLabel;

  /// Form label for the card answer.
  ///
  /// In en, this message translates to:
  /// **'Answer (Markdown)'**
  String get cardEditAnswerLabel;

  /// Form label for the optional hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get cardEditHintLabel;

  /// Form label for the optional source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get cardEditSourceLabel;

  /// Form label for the comma-separated tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get cardEditTagsLabel;

  /// Suspends the card from future study sessions.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get cardSuspend;

  /// Brings a suspended card back into study.
  ///
  /// In en, this message translates to:
  /// **'Unsuspend'**
  String get cardUnsuspend;

  /// Deletes the card's note and both of its cards.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get cardDelete;

  /// Shown when the card editor opens without a valid card.
  ///
  /// In en, this message translates to:
  /// **'Card not found.'**
  String get cardNotFound;

  /// Deck title in the study top bar when studying every deck.
  ///
  /// In en, this message translates to:
  /// **'All decks'**
  String get studyAllDecks;

  /// Study top bar title while studying one tag.
  ///
  /// In en, this message translates to:
  /// **'Tag: {tag}'**
  String studyTagTitle(String tag);

  /// Progress counter in the study top bar.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String studyCount(int current, int total);

  /// Accessibility label of the study close button.
  ///
  /// In en, this message translates to:
  /// **'Exit session'**
  String get studyExitTooltip;

  /// Accessibility label of the study undo button.
  ///
  /// In en, this message translates to:
  /// **'Undo last rating'**
  String get studyUndoTooltip;

  /// Accessibility label of the study overflow menu.
  ///
  /// In en, this message translates to:
  /// **'Card tools'**
  String get studyToolsTooltip;

  /// Title of the confirmation when leaving a started session.
  ///
  /// In en, this message translates to:
  /// **'End session?'**
  String get studyExitTitle;

  /// Body of the leave-session confirmation.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved. End this session now?'**
  String get studyExitBody;

  /// Dismisses the leave-session confirmation.
  ///
  /// In en, this message translates to:
  /// **'Keep studying'**
  String get studyKeepStudying;

  /// Confirms leaving the study session.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get studyEndSession;

  /// Pill marking the question side of a study card.
  ///
  /// In en, this message translates to:
  /// **'FRONT'**
  String get studyFrontPill;

  /// Pill marking the answer side of a study card.
  ///
  /// In en, this message translates to:
  /// **'ANSWER'**
  String get studyAnswerPill;

  /// Button that reveals the card hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get studyHintLabel;

  /// Button that hides the card hint again.
  ///
  /// In en, this message translates to:
  /// **'Hide hint'**
  String get studyHideHint;

  /// Prefix inside the amber hint box.
  ///
  /// In en, this message translates to:
  /// **'Hint:'**
  String get studyHintPrefix;

  /// Small reminder next to the hint button.
  ///
  /// In en, this message translates to:
  /// **'Think first, then reveal'**
  String get studyHintPrompt;

  /// Primary button that flips the card to its answer.
  ///
  /// In en, this message translates to:
  /// **'Show Answer'**
  String get studyShowAnswer;

  /// Small button that flips an answer back to the question.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get studyFrontSide;

  /// Source line beneath a card answer.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String studySource(String source);

  /// Study overflow action that cycles the card text size.
  ///
  /// In en, this message translates to:
  /// **'A+ Text size'**
  String get studyMenuTextSize;

  /// Study overflow action that suspends the current card.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get studyMenuSuspend;

  /// Study overflow action that opens the card editor.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get studyMenuEditCard;

  /// Fallback shown when the study queue is empty.
  ///
  /// In en, this message translates to:
  /// **'No cards in this session.'**
  String get studyNoCards;

  /// Session summary headline when the daily goal is not hit.
  ///
  /// In en, this message translates to:
  /// **'Session complete!'**
  String get summaryTitle;

  /// Session summary headline when the daily goal was hit.
  ///
  /// In en, this message translates to:
  /// **'Daily goal crushed! 🎉'**
  String get summaryGoalCrushed;

  /// Summary stat label.
  ///
  /// In en, this message translates to:
  /// **'Cards done'**
  String get summaryCardsDone;

  /// Summary stat label.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get summaryAccuracy;

  /// Summary stat label.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get summaryXpEarned;

  /// Summary stat label.
  ///
  /// In en, this message translates to:
  /// **'Time spent'**
  String get summaryTimeSpent;

  /// Primary button on the session summary.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get summaryAwesome;

  /// Summary section for the streak reward.
  ///
  /// In en, this message translates to:
  /// **'🔥 Streak updated'**
  String get summaryStreak;

  /// Number of days in the updated streak.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String summaryStreakDays(int days);

  /// Summary section for a level-up.
  ///
  /// In en, this message translates to:
  /// **'⬆ Level progress'**
  String get summaryLevelProgress;

  /// Old and new level after a level-up.
  ///
  /// In en, this message translates to:
  /// **'Lvl {from} → {to}'**
  String summaryLevels(int from, int to);

  /// Summary section for a newly unlocked badge.
  ///
  /// In en, this message translates to:
  /// **'🏅 Badge unlocked'**
  String get summaryBadge;

  /// Shown instead of XP until gamification lands in P10.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get summaryXpPlaceholder;

  /// XP earned in the session summary.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String summaryXpValue(int xp);

  /// Headline of the nothing-due empty state.
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get nothingDueTitle;

  /// Supporting text of the nothing-due empty state.
  ///
  /// In en, this message translates to:
  /// **'Take a breather—your memory is locked in.'**
  String get nothingDueBody;

  /// Time until the next card becomes due.
  ///
  /// In en, this message translates to:
  /// **'Next card in {time}'**
  String nothingDueNext(String time);

  /// Shown when nothing is scheduled because no cards exist.
  ///
  /// In en, this message translates to:
  /// **'No cards yet—import a deck to get started.'**
  String get nothingDueNoCards;

  /// Starts a session that ignores due dates.
  ///
  /// In en, this message translates to:
  /// **'Study anyway'**
  String get studyAnyway;

  /// Leaves the nothing-due screen for the Home tab.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get studyBackToHome;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get badgeFamilyStreak;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Cards Reviewed'**
  String get badgeFamilyCardsReviewed;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Cards Mastered'**
  String get badgeFamilyCardsMastered;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Goals Hit'**
  String get badgeFamilyGoalsHit;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Night Owl'**
  String get badgeFamilyNightOwl;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Early Bird'**
  String get badgeFamilyEarlyBird;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Decks Studied'**
  String get badgeFamilyDecksStudied;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Time Invested'**
  String get badgeFamilyTimeInvested;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Perfect Sessions'**
  String get badgeFamilyPerfectSessions;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get badgeFamilyMarathon;

  /// Badge family name.
  ///
  /// In en, this message translates to:
  /// **'Retention'**
  String get badgeFamilyRetention;

  /// Badge tier name.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get badgeTierBronze;

  /// Badge tier name.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get badgeTierSilver;

  /// Badge tier name.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get badgeTierGold;

  /// Badge tier name.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get badgeTierPlatinum;

  /// Badge tier name.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get badgeTierDiamond;

  /// Pill above the level-up pop-up title.
  ///
  /// In en, this message translates to:
  /// **'✨ LEVEL UP'**
  String get rewardLevelUpPill;

  /// Level-up pop-up title.
  ///
  /// In en, this message translates to:
  /// **'Level {level} Reached!'**
  String rewardLevelUpTitle(int level);

  /// Level-up pop-up supporting text.
  ///
  /// In en, this message translates to:
  /// **'You reached a new level. Keep the streak alive!'**
  String get rewardLevelUpBody;

  /// Primary button on the level-up pop-up.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get rewardLevelUpAction;

  /// Badge pop-up title.
  ///
  /// In en, this message translates to:
  /// **'{family} — {tier} Tier'**
  String rewardBadgeTitle(String family, String tier);

  /// Badge pop-up supporting text.
  ///
  /// In en, this message translates to:
  /// **'Badge unlocked. Keep going for the next tier.'**
  String get rewardBadgeBody;

  /// Primary button on the badge pop-up.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get rewardBadgeAction;

  /// Streak-freeze pop-up title.
  ///
  /// In en, this message translates to:
  /// **'Close call!'**
  String get rewardFreezeTitle;

  /// Streak-freeze pop-up supporting text.
  ///
  /// In en, this message translates to:
  /// **'Your streak freeze saved your {days}-day streak.'**
  String rewardFreezeBody(int days);

  /// Primary button on the streak-freeze pop-up.
  ///
  /// In en, this message translates to:
  /// **'Phew, got it!'**
  String get rewardFreezeAction;

  /// Streak-lost pop-up title.
  ///
  /// In en, this message translates to:
  /// **'Your {days}-day streak ended'**
  String rewardStreakLostTitle(int days);

  /// Streak-lost pop-up supporting text.
  ///
  /// In en, this message translates to:
  /// **'Ready to spark a brand-new one today?'**
  String get rewardStreakLostBody;

  /// Primary button on the streak-lost pop-up.
  ///
  /// In en, this message translates to:
  /// **'Start studying'**
  String get rewardStreakLostStart;

  /// Secondary button on the streak-lost pop-up.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get rewardStreakLostDismiss;

  /// No description provided for @profileGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuestName;

  /// Player's current level in the profile header.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String profileLevel(int level);

  /// No description provided for @profileCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get profileCurrentStreak;

  /// Screen-reader label for the streak flame when no day count is shown.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakSemanticLabel;

  /// Screen-reader label for the streak flame with its day count.
  ///
  /// In en, this message translates to:
  /// **'Streak: {count}'**
  String streakSemanticDays(int count);

  /// Best streak value.
  ///
  /// In en, this message translates to:
  /// **'Best {days}'**
  String profileBestStreak(int days);

  /// No description provided for @profileCardsReviewed.
  ///
  /// In en, this message translates to:
  /// **'Cards reviewed'**
  String get profileCardsReviewed;

  /// Full join date shown on a local profile.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String profileJoined(String date);

  /// No description provided for @profileTotalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get profileTotalXp;

  /// No description provided for @profileShowcase.
  ///
  /// In en, this message translates to:
  /// **'3 Showcase Badges'**
  String get profileShowcase;

  /// No description provided for @profileStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get profileStats;

  /// No description provided for @profileBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get profileBadges;

  /// No description provided for @profileFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get profileFriends;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileGuestSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your progress yours'**
  String get profileGuestSignInTitle;

  /// No description provided for @profileGuestSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add friends and keep your profile with you.'**
  String get profileGuestSignInBody;

  /// No description provided for @profileStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Study Stats'**
  String get profileStatsTitle;

  /// No description provided for @profileReviewsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Reviews per day'**
  String get profileReviewsPerDay;

  /// Selectable review chart range.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String profileDaysToggle(int days);

  /// No description provided for @profileStreakCalendar.
  ///
  /// In en, this message translates to:
  /// **'Streak Calendar'**
  String get profileStreakCalendar;

  /// Current streak duration beside the streak heatmap.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String profileStreakDays(int days);

  /// No description provided for @profileRetentionRate.
  ///
  /// In en, this message translates to:
  /// **'Retention Rate'**
  String get profileRetentionRate;

  /// No description provided for @profileRetentionTarget.
  ///
  /// In en, this message translates to:
  /// **'Target: 90%'**
  String get profileRetentionTarget;

  /// No description provided for @profileCardMaturity.
  ///
  /// In en, this message translates to:
  /// **'Card Maturity'**
  String get profileCardMaturity;

  /// No description provided for @profileNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get profileNew;

  /// No description provided for @profileLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get profileLearning;

  /// No description provided for @profileYoung.
  ///
  /// In en, this message translates to:
  /// **'Young'**
  String get profileYoung;

  /// No description provided for @profileMature.
  ///
  /// In en, this message translates to:
  /// **'Mature'**
  String get profileMature;

  /// No description provided for @profileBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get profileBadgesTitle;

  /// Count of pinned showcase badges.
  ///
  /// In en, this message translates to:
  /// **'Showcase {selected}/3'**
  String profileShowcaseCount(int selected);

  /// No description provided for @profilePinned.
  ///
  /// In en, this message translates to:
  /// **'★ Pinned'**
  String get profilePinned;

  /// No description provided for @profilePin.
  ///
  /// In en, this message translates to:
  /// **'☆ Pin'**
  String get profilePin;

  /// Earned badge date.
  ///
  /// In en, this message translates to:
  /// **'Earned {date}'**
  String profileEarnedDate(String date);

  /// Progress toward the next badge tier.
  ///
  /// In en, this message translates to:
  /// **'{value}/{target} to {tier}'**
  String profileProgress(int value, int target, String tier);

  /// No description provided for @profileAllTiersEarned.
  ///
  /// In en, this message translates to:
  /// **'All tiers earned'**
  String get profileAllTiersEarned;

  /// Retention rate percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String profileRetentionPercent(int percent);

  /// No description provided for @profileEmptyShowcase.
  ///
  /// In en, this message translates to:
  /// **'Earn a badge to pin it here.'**
  String get profileEmptyShowcase;

  /// No description provided for @profileSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get profileSignInAction;

  /// No description provided for @profileReviewsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reviews on this day'**
  String get profileReviewsTooltip;

  /// Heading of the weak tags card on Stats.
  ///
  /// In en, this message translates to:
  /// **'Weak tags'**
  String get profileWeakTags;

  /// Empty state of the weak tags card on Stats.
  ///
  /// In en, this message translates to:
  /// **'Review more cards to see weak tags'**
  String get profileWeakTagsEmpty;

  /// Number of window answers for a weak tag.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String profileWeakTagReviews(int count);

  /// Starts a tag-filtered study session.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get profileWeakTagStudy;

  /// Screen-reader label for a weak tag's Study button.
  ///
  /// In en, this message translates to:
  /// **'Study {tag}'**
  String profileWeakTagStudySemantics(String tag);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsStudySection.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get settingsStudySection;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoal;

  /// No description provided for @settingsDailyGoalValue.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String settingsDailyGoalValue(int count);

  /// No description provided for @settingsLearningSteps.
  ///
  /// In en, this message translates to:
  /// **'Learning steps'**
  String get settingsLearningSteps;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @settingsDailyNudge.
  ///
  /// In en, this message translates to:
  /// **'Daily nudge'**
  String get settingsDailyNudge;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsReminderTime;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsSupportLegal.
  ///
  /// In en, this message translates to:
  /// **'Support & legal'**
  String get settingsSupportLegal;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get settingsTerms;

  /// No description provided for @settingsContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsContactSupport;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupRestore;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoalTitle;

  /// No description provided for @settingsDailyGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Cards per day'**
  String get settingsDailyGoalHint;

  /// No description provided for @settingsLearningStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Global learning steps'**
  String get settingsLearningStepsTitle;

  /// No description provided for @settingsLearningStepsHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes, separated by commas'**
  String get settingsLearningStepsHint;

  /// No description provided for @settingsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String settingsMinutes(int minutes);

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsLegalPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'This text will be added from the project documentation before release.'**
  String get settingsLegalPlaceholder;

  /// No description provided for @settingsReminderNotification.
  ///
  /// In en, this message translates to:
  /// **'Time to review your cards'**
  String get settingsReminderNotification;

  /// No description provided for @settingsReminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Daily review reminders'**
  String get settingsReminderChannelName;

  /// No description provided for @settingsReminderChannel.
  ///
  /// In en, this message translates to:
  /// **'A once-daily study reminder.'**
  String get settingsReminderChannel;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your settings.'**
  String get settingsSaveFailed;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupTitle;

  /// No description provided for @backupExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExportTitle;

  /// No description provided for @backupExportDescription.
  ///
  /// In en, this message translates to:
  /// **'Save all decks, review history, and settings into one portable JSON file.'**
  String get backupExportDescription;

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get backupImportTitle;

  /// No description provided for @backupImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Restore from a previously exported Rattha backup.'**
  String get backupImportDescription;

  /// No description provided for @backupExportButton.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExportButton;

  /// No description provided for @backupChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose backup file'**
  String get backupChooseFile;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace local data?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Replaces all local data. This cannot be undone.'**
  String get backupConfirmMessage;

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupRestoreAction;

  /// No description provided for @backupCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backupCancel;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup ready to share.'**
  String get backupExported;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid Rattha backup.'**
  String get backupInvalid;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the backup.'**
  String get backupExportFailed;

  /// No description provided for @backupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the backup.'**
  String get backupRestoreFailed;

  /// No description provided for @emailAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Account'**
  String get emailAuthTitle;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authEmailLooksGood.
  ///
  /// In en, this message translates to:
  /// **'Looks good!'**
  String get authEmailLooksGood;

  /// No description provided for @authEmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get authEmailEmpty;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get authPasswordEmpty;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 8 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordMismatch;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authTogglePasswordVisibility.
  ///
  /// In en, this message translates to:
  /// **'Show or hide password'**
  String get authTogglePasswordVisibility;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotTitle;

  /// No description provided for @forgotHeadline.
  ///
  /// In en, this message translates to:
  /// **'Locked out?'**
  String get forgotHeadline;

  /// No description provided for @forgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send a fresh reset link right away.'**
  String get forgotBody;

  /// No description provided for @forgotSend.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotSend;

  /// No description provided for @forgotSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent!'**
  String get forgotSentTitle;

  /// No description provided for @forgotSentBody.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox—reset links arrive within 60 seconds.'**
  String get forgotSentBody;

  /// No description provided for @forgotBack.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get forgotBack;

  /// No description provided for @createProfileStep.
  ///
  /// In en, this message translates to:
  /// **'STEP 1 OF 2'**
  String get createProfileStep;

  /// No description provided for @createProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your identity'**
  String get createProfileTitle;

  /// No description provided for @createProfileUsername.
  ///
  /// In en, this message translates to:
  /// **'Unique username'**
  String get createProfileUsername;

  /// No description provided for @createProfileUsernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available · Profanity-safe'**
  String get createProfileUsernameAvailable;

  /// No description provided for @createProfileUsernameChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking availability…'**
  String get createProfileUsernameChecking;

  /// No description provided for @createProfileUsernameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick a username.'**
  String get createProfileUsernameEmpty;

  /// No description provided for @createProfileUsernameLength.
  ///
  /// In en, this message translates to:
  /// **'Use 3–16 characters.'**
  String get createProfileUsernameLength;

  /// No description provided for @createProfileUsernameCharacters.
  ///
  /// In en, this message translates to:
  /// **'Use only a–z, 0–9 and _.'**
  String get createProfileUsernameCharacters;

  /// No description provided for @createProfileUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is taken.'**
  String get createProfileUsernameTaken;

  /// No description provided for @createProfileUsernameProfane.
  ///
  /// In en, this message translates to:
  /// **'Pick a friendlier username.'**
  String get createProfileUsernameProfane;

  /// No description provided for @createProfileAvatarHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose a built-in avatar (12)'**
  String get createProfileAvatarHeading;

  /// No description provided for @createProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get createProfileSave;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountConnectedLabel.
  ///
  /// In en, this message translates to:
  /// **'CONNECTED ACCOUNT'**
  String get accountConnectedLabel;

  /// No description provided for @accountGoogleLinked.
  ///
  /// In en, this message translates to:
  /// **'Google linked'**
  String get accountGoogleLinked;

  /// No description provided for @accountEmailLinked.
  ///
  /// In en, this message translates to:
  /// **'Email account'**
  String get accountEmailLinked;

  /// No description provided for @accountGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re browsing as a guest'**
  String get accountGuestTitle;

  /// No description provided for @accountLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your local decks & review history when upgrading from Guest mode.'**
  String get accountLinkBody;

  /// No description provided for @accountLocalData.
  ///
  /// In en, this message translates to:
  /// **'Your local decks and review history stay on this device.'**
  String get accountLocalData;

  /// No description provided for @accountLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Link to account'**
  String get accountLinkAction;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get accountSignOut;

  /// No description provided for @accountSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out. You\'re back in guest mode with all your local data.'**
  String get accountSignedOut;

  /// No description provided for @accountDangerTitle.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get accountDangerTitle;

  /// No description provided for @accountDangerBody.
  ///
  /// In en, this message translates to:
  /// **'Requires re-authentication and confirmation.'**
  String get accountDangerBody;

  /// No description provided for @accountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get accountDeleteButton;

  /// No description provided for @accountDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get accountDeleteDialogTitle;

  /// No description provided for @accountDeleteDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE below, then confirm with your password or Google. Local decks and review history stay on this device.'**
  String get accountDeleteDialogBody;

  /// No description provided for @accountDeleteConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get accountDeleteConfirmWord;

  /// No description provided for @accountDeleteConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get accountDeleteConfirmHint;

  /// No description provided for @accountDeletePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get accountDeletePasswordHint;

  /// No description provided for @accountDeleteWrongWord.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE exactly to continue.'**
  String get accountDeleteWrongWord;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted. You\'re now a guest; your local decks are safe.'**
  String get accountDeleted;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password (8+ characters).'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authErrorWrongCredentials;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get authErrorTooMany;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please confirm it\'s you to continue.'**
  String get authErrorRecentLogin;

  /// No description provided for @authErrorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is taken.'**
  String get authErrorUsernameTaken;

  /// No description provided for @authErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'The server rejected saving your profile.'**
  String get authErrorPermissionDenied;

  /// No description provided for @authErrorInvalidUsername.
  ///
  /// In en, this message translates to:
  /// **'That username is not valid.'**
  String get authErrorInvalidUsername;

  /// No description provided for @authErrorProfanity.
  ///
  /// In en, this message translates to:
  /// **'Pick a friendlier username.'**
  String get authErrorProfanity;

  /// No description provided for @authErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not available on this build.'**
  String get authErrorUnavailable;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get authErrorUnknown;

  /// Leaderboard screen title.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// Leaderboard scope segment: friends only.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get leaderboardFriends;

  /// Leaderboard scope segment: all players.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get leaderboardGlobal;

  /// Leaderboard period option.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get leaderboardPeriodDaily;

  /// Leaderboard period option.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get leaderboardPeriodWeekly;

  /// Leaderboard period option.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get leaderboardPeriodMonthly;

  /// Leaderboard period option.
  ///
  /// In en, this message translates to:
  /// **'All-time'**
  String get leaderboardPeriodAllTime;

  /// Leaderboard rank-by option.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get leaderboardRankXp;

  /// Leaderboard rank-by option.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get leaderboardRankCards;

  /// Leaderboard rank-by option.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get leaderboardRankStreak;

  /// Leaderboard rank-by option.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get leaderboardRankTime;

  /// Single filter button showing the active period and metric.
  ///
  /// In en, this message translates to:
  /// **'{period} · {rank}'**
  String leaderboardFilterButton(String period, String rank);

  /// Title of the period and rank-by bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Filter leaderboard'**
  String get leaderboardFilterSheetTitle;

  /// Section label inside the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get leaderboardPeriodSection;

  /// Section label inside the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Rank by'**
  String get leaderboardRankSection;

  /// Confirm button of the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get leaderboardApply;

  /// Pinned row label with the signed-in username.
  ///
  /// In en, this message translates to:
  /// **'You (@{username})'**
  String leaderboardYou(String username);

  /// Shown when the signed-in user has no entry on this board.
  ///
  /// In en, this message translates to:
  /// **'Not ranked yet'**
  String get leaderboardUnranked;

  /// Rank position label.
  ///
  /// In en, this message translates to:
  /// **'#{rank}'**
  String leaderboardRankLabel(int rank);

  /// Empty state title for the friends scope.
  ///
  /// In en, this message translates to:
  /// **'No friends on the board yet'**
  String get leaderboardEmptyFriendsTitle;

  /// Empty state body for the friends scope.
  ///
  /// In en, this message translates to:
  /// **'Add friends to compare scores, or switch to Global to see everyone.'**
  String get leaderboardEmptyFriendsBody;

  /// Empty state title for the global scope.
  ///
  /// In en, this message translates to:
  /// **'The board is empty'**
  String get leaderboardEmptyGlobalTitle;

  /// Empty state body for the global scope.
  ///
  /// In en, this message translates to:
  /// **'Finish a study session to claim the first spot.'**
  String get leaderboardEmptyGlobalBody;

  /// Error state title.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the leaderboard'**
  String get leaderboardErrorTitle;

  /// Error state body.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get leaderboardErrorBody;

  /// Banner shown when Firestore reads come from the offline cache.
  ///
  /// In en, this message translates to:
  /// **'Can\'t load the leaderboard offline. Reconnect and retry.'**
  String get leaderboardOffline;

  /// Retry button in the error state.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get leaderboardRetry;

  /// Guest sign-in-required state title.
  ///
  /// In en, this message translates to:
  /// **'Compete with friends & track XP'**
  String get leaderboardSignInTitle;

  /// Guest sign-in-required state body.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join weekly Friends & Global leaderboards and earn showcase badges.'**
  String get leaderboardSignInBody;

  /// Guest sign-in-required state action.
  ///
  /// In en, this message translates to:
  /// **'Sign in to unlock'**
  String get leaderboardSignInCta;

  /// XP value on a leaderboard row, already formatted.
  ///
  /// In en, this message translates to:
  /// **'{value} XP'**
  String leaderboardValueXp(String value);

  /// Cards reviewed value on a leaderboard row.
  ///
  /// In en, this message translates to:
  /// **'{value} cards'**
  String leaderboardValueCards(String value);

  /// Streak length value on a leaderboard row.
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String leaderboardValueStreak(int value);

  /// Study time value with hours and minutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String leaderboardValueTimeHours(int hours, int minutes);

  /// Study time value with minutes only.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String leaderboardValueTimeMinutes(int minutes);

  /// Study time value with seconds only.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String leaderboardValueTimeSeconds(int seconds);

  /// Screen 24 top bar title.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// Username field label on Edit Profile.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get editProfileUsername;

  /// Helper when the username field is editable.
  ///
  /// In en, this message translates to:
  /// **'Can change once every 30 days.'**
  String get editProfileCooldownNote;

  /// Helper when the 30-day username cooldown is active.
  ///
  /// In en, this message translates to:
  /// **'Next change in {days, plural, =1{1 day} other{{days} days}}.'**
  String editProfileCooldownDays(int days);

  /// Eyebrow above the avatar grid.
  ///
  /// In en, this message translates to:
  /// **'Avatar Picker (12)'**
  String get editProfileAvatarHeading;

  /// Primary button on Edit Profile.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editProfileSave;

  /// Snackbar after a successful profile save.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get editProfileSaved;

  /// Inline error when the new username is claimed.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get editProfileUsernameTaken;

  /// Inline error for a malformed username.
  ///
  /// In en, this message translates to:
  /// **'Use 3–16 lowercase letters, numbers or underscores.'**
  String get editProfileUsernameInvalid;

  /// Inline error when the username fails the profanity filter.
  ///
  /// In en, this message translates to:
  /// **'That username isn\'t allowed.'**
  String get editProfileUsernameProfane;

  /// Inline error when the availability check fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check that username. Try again.'**
  String get editProfileUsernameUnavailable;

  /// Generic save failure on Edit Profile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your changes.'**
  String get editProfileFailed;

  /// Shown when a guest opens Edit Profile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to edit your profile.'**
  String get editProfileGuest;

  /// Loading state on Edit Profile.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile…'**
  String get editProfileLoading;

  /// Screen 27 top bar title.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// Eyebrow above the shareable friend code.
  ///
  /// In en, this message translates to:
  /// **'Your Friend Code'**
  String get friendsFriendCodeLabel;

  /// Copies the friend code.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get friendsCopy;

  /// Shares the friend code through the OS sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get friendsShare;

  /// Snackbar after copying the code.
  ///
  /// In en, this message translates to:
  /// **'Friend code copied'**
  String get friendsCopied;

  /// Text shared with the friend code.
  ///
  /// In en, this message translates to:
  /// **'Add me on Rattha! My friend code is {code}.'**
  String friendsShareMessage(String code);

  /// Placeholder of the Add by code field.
  ///
  /// In en, this message translates to:
  /// **'Enter friend code...'**
  String get friendsAddByCodeHint;

  /// Add by code button.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get friendsAdd;

  /// Section heading for incoming requests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests ({count})'**
  String friendsPendingHeading(int count);

  /// Section heading for the friends list.
  ///
  /// In en, this message translates to:
  /// **'Friends ({count})'**
  String friendsFriendsHeading(int count);

  /// Empty friends list state.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Share your code to get started.'**
  String get friendsEmpty;

  /// Accepts an incoming friend request.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get friendsAccept;

  /// Declines an incoming friend request.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get friendsDecline;

  /// Snackbar after sending a request by code.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent'**
  String get friendsRequestSent;

  /// Add-by-code error: unknown code.
  ///
  /// In en, this message translates to:
  /// **'No user has that friend code.'**
  String get friendsErrorNotFound;

  /// Add-by-code error: already friends.
  ///
  /// In en, this message translates to:
  /// **'You\'re already friends.'**
  String get friendsErrorAlreadyFriends;

  /// Add-by-code error: own code.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code.'**
  String get friendsErrorYourself;

  /// Add-by-code error: one side blocked the other.
  ///
  /// In en, this message translates to:
  /// **'This user isn\'t available.'**
  String get friendsErrorBlocked;

  /// Add-by-code error: malformed code.
  ///
  /// In en, this message translates to:
  /// **'Friend codes are 8 letters and numbers.'**
  String get friendsErrorInvalidCode;

  /// Accept/decline error when the request vanished.
  ///
  /// In en, this message translates to:
  /// **'That request is no longer available.'**
  String get friendsErrorNoRequest;

  /// Network failure in the friends feature.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Rattha. Check your connection.'**
  String get friendsErrorNetwork;

  /// Generic friends failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get friendsErrorGeneric;

  /// Guest state title on Friends.
  ///
  /// In en, this message translates to:
  /// **'Friends are online'**
  String get friendsGuestTitle;

  /// Guest state body on Friends.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add friends by code and see them on your leaderboard.'**
  String get friendsGuestBody;

  /// Guest state action on Friends.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get friendsGuestCta;

  /// Friend code loading failure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your friend code.'**
  String get friendsCodeFailed;

  /// Title when a block hides someone's profile.
  ///
  /// In en, this message translates to:
  /// **'Profile unavailable'**
  String get otherProfileUnavailableTitle;

  /// Top bar title while another profile is loading.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get otherProfileTitle;

  /// Body when a block hides someone's profile.
  ///
  /// In en, this message translates to:
  /// **'This user can\'t be shown.'**
  String get otherProfileUnavailableBody;

  /// Subtitle under another user's username.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · Joined {date}'**
  String otherProfileLevelJoined(int level, String date);

  /// Best streak label on another user's profile.
  ///
  /// In en, this message translates to:
  /// **'Best {days} days'**
  String otherProfileBestStreak(int days);

  /// Cards reviewed label on another user's profile.
  ///
  /// In en, this message translates to:
  /// **'Cards reviewed'**
  String get otherProfileCardsReviewed;

  /// Showcase heading on another user's profile.
  ///
  /// In en, this message translates to:
  /// **'Showcase Badges'**
  String get otherProfileShowcase;

  /// Empty showcase state on another user's profile.
  ///
  /// In en, this message translates to:
  /// **'No badges showcased yet.'**
  String get otherProfileEmptyShowcase;

  /// Sends a friend request from another user's profile.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get otherProfileAddFriend;

  /// Removes a friend from another user's profile.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get otherProfileRemoveFriend;

  /// Accepts an incoming request from its profile screen.
  ///
  /// In en, this message translates to:
  /// **'Accept request'**
  String get otherProfileAccept;

  /// Semantic label of the ... menu on another profile.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get otherProfileMenu;

  /// Report item in the profile menu.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get otherProfileReport;

  /// Block item in the profile menu.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get otherProfileBlock;

  /// Error state on another user's profile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this profile.'**
  String get otherProfileLoadFailed;

  /// Snackbar after removing a friend.
  ///
  /// In en, this message translates to:
  /// **'Friend removed'**
  String get otherProfileFriendRemoved;

  /// Snackbar after sending a request from the profile.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent'**
  String get otherProfileFriendAdded;

  /// Pop-up P5 title.
  ///
  /// In en, this message translates to:
  /// **'Report @{username}'**
  String reportTitle(String username);

  /// Report reason: offensive username.
  ///
  /// In en, this message translates to:
  /// **'Offensive username'**
  String get reportReasonOffensive;

  /// Report reason: cheating.
  ///
  /// In en, this message translates to:
  /// **'Cheating'**
  String get reportReasonCheating;

  /// Report reason: harassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reportReasonHarassment;

  /// Report reason: other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// Label above the optional report note.
  ///
  /// In en, this message translates to:
  /// **'Optional note'**
  String get reportNoteLabel;

  /// Character counter for the report note.
  ///
  /// In en, this message translates to:
  /// **'{count} / 200'**
  String reportNoteCounter(int count);

  /// Placeholder of the report note.
  ///
  /// In en, this message translates to:
  /// **'Add details...'**
  String get reportNoteHint;

  /// Inline error for an over-long report note.
  ///
  /// In en, this message translates to:
  /// **'Keep the note under 200 characters.'**
  String get reportNoteTooLong;

  /// Cancels the report dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reportCancel;

  /// Submits the report.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get reportSubmit;

  /// Snackbar after a report is written.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the report.'**
  String get reportThanks;

  /// Report submission failure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the report.'**
  String get reportFailed;

  /// Block confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Block @{username}?'**
  String blockTitle(String username);

  /// Block confirmation explanation.
  ///
  /// In en, this message translates to:
  /// **'Hides you both ways. Unblock in Settings.'**
  String get blockBody;

  /// Cancels the block confirmation.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get blockCancel;

  /// Confirms the block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockConfirm;

  /// Snackbar after blocking someone.
  ///
  /// In en, this message translates to:
  /// **'Blocked @{username}. Unblock in Settings.'**
  String blockDone(String username);

  /// Block failure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t block this user.'**
  String get blockFailed;

  /// Screen 31 top bar title.
  ///
  /// In en, this message translates to:
  /// **'Blocked Users'**
  String get blockedUsersTitle;

  /// Empty blocked users state.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get blockedUsersEmpty;

  /// Block date under a blocked user.
  ///
  /// In en, this message translates to:
  /// **'Blocked {date}'**
  String blockedUsersBlockedOn(String date);

  /// Unblock button on a blocked user row.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedUsersUnblock;

  /// Snackbar after unblocking.
  ///
  /// In en, this message translates to:
  /// **'Unblocked @{username}'**
  String blockedUsersUnblocked(String username);

  /// Unblock failure.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unblock this user.'**
  String get blockedUsersFailed;

  /// Settings row that opens screen 31.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settingsBlockedUsers;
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
