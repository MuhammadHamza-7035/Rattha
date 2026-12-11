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

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeGreetingPlaceholderName => 'Hi there';

  @override
  String homeLevelPill(int level) {
    return 'Lvl $level';
  }

  @override
  String homeXpOfLevel(String xp, String target) {
    return '$xp / $target XP';
  }

  @override
  String homeXpToNextLevel(int remaining, int nextLevel) {
    return '$remaining to Lvl $nextLevel';
  }

  @override
  String get homeDailyLabel => 'Daily';

  @override
  String get homeGoalLabel => 'Goal';

  @override
  String get homeGuestTitle => 'Guest mode';

  @override
  String get homeGuestBody => 'Sign in to unlock XP & leaderboards';

  @override
  String get homeGuestSignIn => 'Sign in';

  @override
  String homeStudyAllDue(int count) {
    return 'Study all due ($count)';
  }

  @override
  String get homeYourDecks => 'Your Decks';

  @override
  String get homeCountsLegend => 'Due · New · Learn';

  @override
  String get homeDuePill => 'Due';

  @override
  String get homeNewPill => 'New';

  @override
  String get homeLearningPill => 'Learning';

  @override
  String get homeExpandDeck => 'Expand deck';

  @override
  String get homeCollapseDeck => 'Collapse deck';

  @override
  String get homeEmptyTitle => 'No decks yet!';

  @override
  String get homeEmptyBody =>
      'Paste AI-generated Q&A notes or import a .md file to build your first deck in seconds.';

  @override
  String get homeImportFirstDeck => 'Import your first Markdown deck';

  @override
  String get homeImportTooltip => 'Import Markdown';

  @override
  String get importTitle => 'Import Cards';

  @override
  String get importMagicTitle => '✨ Magic Markdown Import';

  @override
  String get importMagicBody =>
      'Copy our prompt, feed it to any AI with your lecture notes, and bring the Markdown back here.';

  @override
  String get importCopyPrompt => 'Copy Prompt';

  @override
  String get importPromptCopied => 'Prompt copied to clipboard';

  @override
  String get importStep1 => 'Copy the Rattha AI prompt';

  @override
  String get importStep2 => 'Generate Markdown Q&A cards';

  @override
  String get importStep3 => 'Paste text or pick a .md file';

  @override
  String get importGoToPaste => 'Go to Paste / Pick File';

  @override
  String get importPasteTitle => 'Paste or Pick File';

  @override
  String get importPaste => 'Paste';

  @override
  String get importClipboardEmpty => 'Nothing to paste—the clipboard is empty.';

  @override
  String get importPasteHintTitle => 'Need an AI prompt?';

  @override
  String get importPasteHintBody => 'Format notes into Q:/A: cards';

  @override
  String get importMarkdownHint => 'Paste or type Markdown here';

  @override
  String get importOr => '— OR —';

  @override
  String get importPickFile => 'Pick a .md file';

  @override
  String get importPickFileBody => 'Tap to browse device storage';

  @override
  String get importPreviewAction => 'Preview Import';

  @override
  String get importNothingToImport => 'Paste some Markdown first.';

  @override
  String get importFileReadError =>
      'Could not read that file. Try another .md file.';

  @override
  String get importPreviewTitle => 'Import Preview';

  @override
  String get importDeckName => 'Deck Name';

  @override
  String get importDeckNameAutoFilled => 'Auto-filled';

  @override
  String importCardsOkCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards OK',
      one: '1 card OK',
    );
    return '$_temp0';
  }

  @override
  String importCardsNeedFixing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need fixing',
      one: '1 needs fixing',
    );
    return '$_temp0';
  }

  @override
  String importDuplicatesFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duplicates found',
      one: '1 duplicate found',
    );
    return '$_temp0';
  }

  @override
  String get importView => 'View';

  @override
  String get importEdit => 'Edit';

  @override
  String get importDelete => 'Delete';

  @override
  String get importSkipBad => 'Skip bad cards';

  @override
  String get importSkipBadEnabled => 'Skipping bad cards';

  @override
  String get importCreateDeck => 'Create Deck';

  @override
  String get importFixOrDeleteBad =>
      'Fix or delete the bad cards, or skip them before creating.';

  @override
  String get importCommitFailed => 'Import failed. Please try again.';

  @override
  String importCardIssueHeader(int number, String issue) {
    return 'Card #$number · $issue';
  }

  @override
  String get importIssueAnswerEmpty => 'Missing answer';

  @override
  String get importIssueQuestionEmpty => 'Missing question';

  @override
  String get importIssueFenceOpen => 'Unclosed code block';

  @override
  String get importIssueDuplicate => 'Duplicate question';

  @override
  String get importIssueGeneric => 'Needs fixing';

  @override
  String importQuestionPrefix(String question) {
    return 'Q: $question';
  }

  @override
  String importFixCardTitle(int number) {
    return 'Fix Card #$number';
  }

  @override
  String get importIssueLabel => 'Issue';

  @override
  String get importQuestionLabel => 'Question';

  @override
  String get importAnswerLabel => 'Answer (Markdown)';

  @override
  String get importAnswerHint => 'Type answer here...';

  @override
  String get importHintLabel => 'Hint';

  @override
  String get importSourceLabel => 'Source';

  @override
  String get importTagsLabel => 'Tags';

  @override
  String get importTagsHelper => 'Comma separated';

  @override
  String get importSaveCard => 'Save card';

  @override
  String get importQuestionRequired => 'Question can\'t be empty.';

  @override
  String get importAnswerRequired => 'Answer can\'t be empty.';

  @override
  String get importCardNotFound => 'Card not found.';

  @override
  String get importNameDeckBadge => 'No # heading found';

  @override
  String get importNameDeckTitle => 'Name your deck';

  @override
  String get importNameDeckBody =>
      'Your Markdown had no top heading. Give this deck a memorable name.';

  @override
  String get importDeckNameLabel => 'Deck name';

  @override
  String get importCancel => 'Cancel';

  @override
  String get importContinue => 'Continue';

  @override
  String get importDeckNameRequired => 'Enter a deck name.';

  @override
  String importSameNameTitle(String deckName) {
    return '\"$deckName\" already exists';
  }

  @override
  String get importSameNameBody => 'Asked once for the whole import.';

  @override
  String get importMerge => 'Merge';

  @override
  String get importMergeBody => 'Keep progress and add new cards.';

  @override
  String get importReplace => 'Replace';

  @override
  String get importReplaceBody => 'Overwrites existing deck & review history.';

  @override
  String get importLosesProgress => 'Loses progress';

  @override
  String get importCreateCopy => 'Create copy';

  @override
  String importCreateCopyBody(String deckName) {
    return 'Import as \"$deckName (2)\".';
  }

  @override
  String get importConfirmChoice => 'Confirm choice';

  @override
  String get importDuplicatesTitle => 'Duplicates';

  @override
  String get importDuplicatesBody => 'These cards are skipped by default.';

  @override
  String get importSuccessTitle => 'Deck ready to roll! 🎉';

  @override
  String importCardsAdded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards added',
      one: '1 card added',
    );
    return '$_temp0';
  }

  @override
  String importSubDecks(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sub-decks',
      one: '1 sub-deck',
    );
    return '$_temp0';
  }

  @override
  String importDuplicatesSkipped(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dupes skipped',
      one: '1 dupe skipped',
    );
    return '$_temp0';
  }

  @override
  String get importStudyNow => 'Study now';

  @override
  String get importBackToHome => 'Back to Home';
}
