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
  String get homeQuick5 => 'Quick 5';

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

  @override
  String get commonCancel => 'Cancel';

  @override
  String deckStudy(int count) {
    return 'Study ($count)';
  }

  @override
  String get deckStudyAnyway => 'Study anyway';

  @override
  String deckDuePill(int count) {
    return '$count due';
  }

  @override
  String deckNewPill(int count) {
    return '$count new';
  }

  @override
  String deckLearningPill(int count) {
    return '$count learning';
  }

  @override
  String get deckSearchHint => 'Search cards...';

  @override
  String get deckTagAll => 'All';

  @override
  String get deckBadgeReversed => 'Reversed';

  @override
  String get deckBadgeSuspended => 'Suspended';

  @override
  String get deckEmptyCards => 'No cards match your search.';

  @override
  String get deckNoCards => 'This deck has no cards yet.';

  @override
  String get deckNotFound => 'Deck not found.';

  @override
  String get deckSettingsTooltip => 'Deck Settings';

  @override
  String get deckDeleteTooltip => 'Delete Deck';

  @override
  String get deckDeleteDestructive => 'DESTRUCTIVE ACTION';

  @override
  String deckDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String deckDeleteBody(int count) {
    return 'This permanently removes all $count cards and spaced-repetition history in this deck.';
  }

  @override
  String get deckDeleteConfirm => 'Delete deck';

  @override
  String get deckSettingsTitle => 'Deck Settings';

  @override
  String deckSettingsInherited(String parent) {
    return 'Inherited from $parent';
  }

  @override
  String get deckSettingsInheritedFallback => 'Inherited from parent';

  @override
  String get deckSettingsDefaults => 'Using app defaults';

  @override
  String get deckSettingsDefaultsBody =>
      'No parent deck sets these values yet.';

  @override
  String get deckSettingsInheritedBody =>
      'Changes here create custom settings for this deck.';

  @override
  String get deckSettingsCustom => 'Custom settings';

  @override
  String get deckSettingsCustomBody => 'This deck overrides its parent.';

  @override
  String get deckSettingsCustomize => 'Customize';

  @override
  String get deckSettingsNewPerDay => 'New cards / day';

  @override
  String get deckSettingsMaxReviews => 'Max reviews / day';

  @override
  String get deckSettingsShuffleNew => 'Shuffle new cards';

  @override
  String get deckSettingsShuffleReviews => 'Shuffle reviews';

  @override
  String get deckSettingsRetention => 'Target retention';

  @override
  String deckRetentionPercent(int value) {
    return '$value%';
  }

  @override
  String get cardEditTitle => 'Edit Card';

  @override
  String get cardEditReversedLabel => 'Reversed Pair:';

  @override
  String get cardEditReversedInfo => 'Editing updates both sides of this note.';

  @override
  String get cardQuestionRequired => 'Question can\'t be empty.';

  @override
  String get cardAnswerRequired => 'Answer can\'t be empty.';

  @override
  String get cardEditSave => 'Save';

  @override
  String get cardEditQuestionLabel => 'Question';

  @override
  String get cardEditAnswerLabel => 'Answer (Markdown)';

  @override
  String get cardEditHintLabel => 'Hint';

  @override
  String get cardEditSourceLabel => 'Source';

  @override
  String get cardEditTagsLabel => 'Tags';

  @override
  String get cardSuspend => 'Suspend';

  @override
  String get cardUnsuspend => 'Unsuspend';

  @override
  String get cardDelete => 'Delete';

  @override
  String get cardNotFound => 'Card not found.';

  @override
  String get studyAllDecks => 'All decks';

  @override
  String studyTagTitle(String tag) {
    return 'Tag: $tag';
  }

  @override
  String studyCount(int current, int total) {
    return '$current / $total';
  }

  @override
  String get studyExitTooltip => 'Exit session';

  @override
  String get studyUndoTooltip => 'Undo last rating';

  @override
  String get studyToolsTooltip => 'Card tools';

  @override
  String get studyExitTitle => 'End session?';

  @override
  String get studyExitBody => 'Your progress is saved. End this session now?';

  @override
  String get studyKeepStudying => 'Keep studying';

  @override
  String get studyEndSession => 'End session';

  @override
  String get studyFrontPill => 'FRONT';

  @override
  String get studyAnswerPill => 'ANSWER';

  @override
  String get studyHintLabel => 'Hint';

  @override
  String get studyHideHint => 'Hide hint';

  @override
  String get studyHintPrefix => 'Hint:';

  @override
  String get studyHintPrompt => 'Think first, then reveal';

  @override
  String get studyShowAnswer => 'Show Answer';

  @override
  String get studyFrontSide => 'Front';

  @override
  String studySource(String source) {
    return 'Source: $source';
  }

  @override
  String get studyMenuTextSize => 'A+ Text size';

  @override
  String get studyMenuSuspend => 'Suspend';

  @override
  String get studyMenuEditCard => 'Edit card';

  @override
  String get studyNoCards => 'No cards in this session.';

  @override
  String get summaryTitle => 'Session complete!';

  @override
  String get summaryGoalCrushed => 'Daily goal crushed! 🎉';

  @override
  String get summaryCardsDone => 'Cards done';

  @override
  String get summaryAccuracy => 'Accuracy';

  @override
  String get summaryXpEarned => 'XP earned';

  @override
  String get summaryTimeSpent => 'Time spent';

  @override
  String get summaryAwesome => 'Awesome!';

  @override
  String get summaryStreak => '🔥 Streak updated';

  @override
  String summaryStreakDays(int days) {
    return '$days days';
  }

  @override
  String get summaryLevelProgress => '⬆ Level progress';

  @override
  String summaryLevels(int from, int to) {
    return 'Lvl $from → $to';
  }

  @override
  String get summaryBadge => '🏅 Badge unlocked';

  @override
  String get summaryXpPlaceholder => '—';

  @override
  String summaryXpValue(int xp) {
    return '+$xp XP';
  }

  @override
  String get nothingDueTitle => 'All caught up!';

  @override
  String get nothingDueBody => 'Take a breather—your memory is locked in.';

  @override
  String nothingDueNext(String time) {
    return 'Next card in $time';
  }

  @override
  String get nothingDueNoCards => 'No cards yet—import a deck to get started.';

  @override
  String get studyAnyway => 'Study anyway';

  @override
  String get studyBackToHome => 'Back to Home';

  @override
  String get badgeFamilyStreak => 'Streak';

  @override
  String get badgeFamilyCardsReviewed => 'Cards Reviewed';

  @override
  String get badgeFamilyCardsMastered => 'Cards Mastered';

  @override
  String get badgeFamilyGoalsHit => 'Goals Hit';

  @override
  String get badgeFamilyNightOwl => 'Night Owl';

  @override
  String get badgeFamilyEarlyBird => 'Early Bird';

  @override
  String get badgeFamilyDecksStudied => 'Decks Studied';

  @override
  String get badgeFamilyTimeInvested => 'Time Invested';

  @override
  String get badgeFamilyPerfectSessions => 'Perfect Sessions';

  @override
  String get badgeFamilyMarathon => 'Marathon';

  @override
  String get badgeFamilyRetention => 'Retention';

  @override
  String get badgeTierBronze => 'Bronze';

  @override
  String get badgeTierSilver => 'Silver';

  @override
  String get badgeTierGold => 'Gold';

  @override
  String get badgeTierPlatinum => 'Platinum';

  @override
  String get badgeTierDiamond => 'Diamond';

  @override
  String get rewardLevelUpPill => '✨ LEVEL UP';

  @override
  String rewardLevelUpTitle(int level) {
    return 'Level $level Reached!';
  }

  @override
  String get rewardLevelUpBody =>
      'You reached a new level. Keep the streak alive!';

  @override
  String get rewardLevelUpAction => 'Awesome!';

  @override
  String rewardBadgeTitle(String family, String tier) {
    return '$family — $tier Tier';
  }

  @override
  String get rewardBadgeBody => 'Badge unlocked. Keep going for the next tier.';

  @override
  String get rewardBadgeAction => 'Awesome!';

  @override
  String get rewardFreezeTitle => 'Close call!';

  @override
  String rewardFreezeBody(int days) {
    return 'Your streak freeze saved your $days-day streak.';
  }

  @override
  String get rewardFreezeAction => 'Phew, got it!';

  @override
  String rewardStreakLostTitle(int days) {
    return 'Your $days-day streak ended';
  }

  @override
  String get rewardStreakLostBody => 'Ready to spark a brand-new one today?';

  @override
  String get rewardStreakLostStart => 'Start studying';

  @override
  String get rewardStreakLostDismiss => 'Dismiss';

  @override
  String get profileGuestName => 'Guest';

  @override
  String profileLevel(int level) {
    return 'Level $level';
  }

  @override
  String get profileCurrentStreak => 'Current streak';

  @override
  String get streakSemanticLabel => 'Streak';

  @override
  String streakSemanticDays(int count) {
    return 'Streak: $count';
  }

  @override
  String profileBestStreak(int days) {
    return 'Best $days';
  }

  @override
  String get profileCardsReviewed => 'Cards reviewed';

  @override
  String profileJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get profileTotalXp => 'Total XP';

  @override
  String get profileShowcase => '3 Showcase Badges';

  @override
  String get profileStats => 'Stats';

  @override
  String get profileBadges => 'Badges';

  @override
  String get profileFriends => 'Friends';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileGuestSignInTitle => 'Make your progress yours';

  @override
  String get profileGuestSignInBody =>
      'Sign in to add friends and keep your profile with you.';

  @override
  String get profileStatsTitle => 'Study Stats';

  @override
  String get profileReviewsPerDay => 'Reviews per day';

  @override
  String profileDaysToggle(int days) {
    return '$days days';
  }

  @override
  String get profileStreakCalendar => 'Streak Calendar';

  @override
  String profileStreakDays(int days) {
    return '$days days';
  }

  @override
  String get profileRetentionRate => 'Retention Rate';

  @override
  String get profileRetentionTarget => 'Target: 90%';

  @override
  String get profileCardMaturity => 'Card Maturity';

  @override
  String get profileNew => 'New';

  @override
  String get profileLearning => 'Learning';

  @override
  String get profileYoung => 'Young';

  @override
  String get profileMature => 'Mature';

  @override
  String get profileBadgesTitle => 'Badges';

  @override
  String profileShowcaseCount(int selected) {
    return 'Showcase $selected/3';
  }

  @override
  String get profilePinned => '★ Pinned';

  @override
  String get profilePin => '☆ Pin';

  @override
  String profileEarnedDate(String date) {
    return 'Earned $date';
  }

  @override
  String profileProgress(int value, int target, String tier) {
    return '$value/$target to $tier';
  }

  @override
  String get profileAllTiersEarned => 'All tiers earned';

  @override
  String profileRetentionPercent(int percent) {
    return '$percent%';
  }

  @override
  String get profileEmptyShowcase => 'Earn a badge to pin it here.';

  @override
  String get profileSignInAction => 'Sign in';

  @override
  String get profileReviewsTooltip => 'Reviews on this day';

  @override
  String get profileWeakTags => 'Weak tags';

  @override
  String get profileWeakTagsEmpty => 'Review more cards to see weak tags';

  @override
  String profileWeakTagReviews(int count) {
    return '$count reviews';
  }

  @override
  String get profileWeakTagStudy => 'Study';

  @override
  String profileWeakTagStudySemantics(String tag) {
    return 'Study $tag';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsStudySection => 'Study';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String settingsDailyGoalValue(int count) {
    return '$count cards';
  }

  @override
  String get settingsLearningSteps => 'Learning steps';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsDailyNudge => 'Daily nudge';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsSupportLegal => 'Support & legal';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms';

  @override
  String get settingsContactSupport => 'Contact support';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsBackupRestore => 'Backup & Restore';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDailyGoalTitle => 'Daily goal';

  @override
  String get settingsDailyGoalHint => 'Cards per day';

  @override
  String get settingsLearningStepsTitle => 'Global learning steps';

  @override
  String get settingsLearningStepsHint => 'Minutes, separated by commas';

  @override
  String settingsMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsLegalPlaceholder =>
      'This text will be added from the project documentation before release.';

  @override
  String get settingsReminderNotification => 'Time to review your cards';

  @override
  String get settingsReminderChannelName => 'Daily review reminders';

  @override
  String get settingsReminderChannel => 'A once-daily study reminder.';

  @override
  String get settingsSaveFailed => 'Could not save your settings.';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get backupExportTitle => 'Export backup';

  @override
  String get backupExportDescription =>
      'Save all decks, review history, and settings into one portable JSON file.';

  @override
  String get backupImportTitle => 'Import from file';

  @override
  String get backupImportDescription =>
      'Restore from a previously exported Rattha backup.';

  @override
  String get backupExportButton => 'Export backup';

  @override
  String get backupChooseFile => 'Choose backup file';

  @override
  String get backupConfirmTitle => 'Replace local data?';

  @override
  String get backupConfirmMessage =>
      'Replaces all local data. This cannot be undone.';

  @override
  String get backupRestoreAction => 'Restore backup';

  @override
  String get backupCancel => 'Cancel';

  @override
  String get backupExported => 'Backup ready to share.';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupInvalid => 'This file is not a valid Rattha backup.';

  @override
  String get backupExportFailed => 'Could not export the backup.';

  @override
  String get backupRestoreFailed => 'Could not restore the backup.';

  @override
  String get emailAuthTitle => 'Email Account';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authEmailLooksGood => 'Looks good!';

  @override
  String get authEmailEmpty => 'Enter your email address.';

  @override
  String get authEmailInvalid => 'Enter a valid email address.';

  @override
  String get authPasswordEmpty => 'Enter your password.';

  @override
  String get authPasswordTooShort => 'Must be at least 8 characters.';

  @override
  String get authPasswordMismatch => 'Passwords do not match.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authTogglePasswordVisibility => 'Show or hide password';

  @override
  String get forgotTitle => 'Reset Password';

  @override
  String get forgotHeadline => 'Locked out?';

  @override
  String get forgotBody =>
      'Enter your email and we\'ll send a fresh reset link right away.';

  @override
  String get forgotSend => 'Send reset link';

  @override
  String get forgotSentTitle => 'Sent!';

  @override
  String get forgotSentBody =>
      'Check your inbox—reset links arrive within 60 seconds.';

  @override
  String get forgotBack => 'Back to sign in';

  @override
  String get createProfileStep => 'STEP 1 OF 2';

  @override
  String get createProfileTitle => 'Pick your identity';

  @override
  String get createProfileUsername => 'Unique username';

  @override
  String get createProfileUsernameAvailable => 'Available · Profanity-safe';

  @override
  String get createProfileUsernameChecking => 'Checking availability…';

  @override
  String get createProfileUsernameEmpty => 'Pick a username.';

  @override
  String get createProfileUsernameLength => 'Use 3–16 characters.';

  @override
  String get createProfileUsernameCharacters => 'Use only a–z, 0–9 and _.';

  @override
  String get createProfileUsernameTaken => 'That username is taken.';

  @override
  String get createProfileUsernameProfane => 'Pick a friendlier username.';

  @override
  String get createProfileAvatarHeading => 'Choose a built-in avatar (12)';

  @override
  String get createProfileSave => 'Save & Continue';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountConnectedLabel => 'CONNECTED ACCOUNT';

  @override
  String get accountGoogleLinked => 'Google linked';

  @override
  String get accountEmailLinked => 'Email account';

  @override
  String get accountGuestTitle => 'You\'re browsing as a guest';

  @override
  String get accountLinkBody =>
      'Keep your local decks & review history when upgrading from Guest mode.';

  @override
  String get accountLocalData =>
      'Your local decks and review history stay on this device.';

  @override
  String get accountLinkAction => 'Link to account';

  @override
  String get accountSignOut => 'Sign Out';

  @override
  String get accountSignedOut =>
      'Signed out. You\'re back in guest mode with all your local data.';

  @override
  String get accountDangerTitle => 'Danger Zone';

  @override
  String get accountDangerBody =>
      'Requires re-authentication and confirmation.';

  @override
  String get accountDeleteButton => 'Delete Account';

  @override
  String get accountDeleteDialogTitle => 'Delete account?';

  @override
  String get accountDeleteDialogBody =>
      'Type DELETE below, then confirm with your password or Google. Local decks and review history stay on this device.';

  @override
  String get accountDeleteConfirmWord => 'DELETE';

  @override
  String get accountDeleteConfirmHint => 'Type DELETE';

  @override
  String get accountDeletePasswordHint => 'Your password';

  @override
  String get accountDeleteWrongWord => 'Type DELETE exactly to continue.';

  @override
  String get accountDeleteConfirm => 'Delete forever';

  @override
  String get accountDeleted =>
      'Account deleted. You\'re now a guest; your local decks are safe.';

  @override
  String get authErrorInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrorWeakPassword =>
      'Choose a stronger password (8+ characters).';

  @override
  String get authErrorEmailInUse => 'An account already exists for this email.';

  @override
  String get authErrorWrongCredentials => 'Email or password is incorrect.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooMany =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get authErrorNetwork => 'Check your internet connection.';

  @override
  String get authErrorRecentLogin => 'Please confirm it\'s you to continue.';

  @override
  String get authErrorUsernameTaken => 'That username is taken.';

  @override
  String get authErrorPermissionDenied =>
      'The server rejected saving your profile.';

  @override
  String get authErrorInvalidUsername => 'That username is not valid.';

  @override
  String get authErrorProfanity => 'Pick a friendlier username.';

  @override
  String get authErrorUnavailable => 'Sign-in is not available on this build.';

  @override
  String get authErrorUnknown => 'Something went wrong.';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardFriends => 'Friends';

  @override
  String get leaderboardGlobal => 'Global';

  @override
  String get leaderboardPeriodDaily => 'Daily';

  @override
  String get leaderboardPeriodWeekly => 'Weekly';

  @override
  String get leaderboardPeriodMonthly => 'Monthly';

  @override
  String get leaderboardPeriodAllTime => 'All-time';

  @override
  String get leaderboardRankXp => 'XP';

  @override
  String get leaderboardRankCards => 'Cards';

  @override
  String get leaderboardRankStreak => 'Streak';

  @override
  String get leaderboardRankTime => 'Time';

  @override
  String leaderboardFilterButton(String period, String rank) {
    return '$period · $rank';
  }

  @override
  String get leaderboardFilterSheetTitle => 'Filter leaderboard';

  @override
  String get leaderboardPeriodSection => 'Period';

  @override
  String get leaderboardRankSection => 'Rank by';

  @override
  String get leaderboardApply => 'Apply';

  @override
  String leaderboardYou(String username) {
    return 'You (@$username)';
  }

  @override
  String get leaderboardUnranked => 'Not ranked yet';

  @override
  String leaderboardRankLabel(int rank) {
    return '#$rank';
  }

  @override
  String get leaderboardEmptyFriendsTitle => 'No friends on the board yet';

  @override
  String get leaderboardEmptyFriendsBody =>
      'Add friends to compare scores, or switch to Global to see everyone.';

  @override
  String get leaderboardEmptyGlobalTitle => 'The board is empty';

  @override
  String get leaderboardEmptyGlobalBody =>
      'Finish a study session to claim the first spot.';

  @override
  String get leaderboardErrorTitle => 'Couldn\'t load the leaderboard';

  @override
  String get leaderboardErrorBody => 'Check your connection and try again.';

  @override
  String get leaderboardOffline =>
      'Can\'t load the leaderboard offline. Reconnect and retry.';

  @override
  String get leaderboardRetry => 'Retry';

  @override
  String get leaderboardSignInTitle => 'Compete with friends & track XP';

  @override
  String get leaderboardSignInBody =>
      'Sign in to join weekly Friends & Global leaderboards and earn showcase badges.';

  @override
  String get leaderboardSignInCta => 'Sign in to unlock';

  @override
  String leaderboardValueXp(String value) {
    return '$value XP';
  }

  @override
  String leaderboardValueCards(String value) {
    return '$value cards';
  }

  @override
  String leaderboardValueStreak(int value) {
    return '$value days';
  }

  @override
  String leaderboardValueTimeHours(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String leaderboardValueTimeMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String leaderboardValueTimeSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get editProfileUsername => 'Username';

  @override
  String get editProfileCooldownNote => 'Can change once every 30 days.';

  @override
  String editProfileCooldownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Next change in $_temp0.';
  }

  @override
  String get editProfileAvatarHeading => 'Avatar Picker (12)';

  @override
  String get editProfileSave => 'Save Changes';

  @override
  String get editProfileSaved => 'Profile updated';

  @override
  String get editProfileUsernameTaken => 'That username is already taken.';

  @override
  String get editProfileUsernameInvalid =>
      'Use 3–16 lowercase letters, numbers or underscores.';

  @override
  String get editProfileUsernameProfane => 'That username isn\'t allowed.';

  @override
  String get editProfileUsernameUnavailable =>
      'Couldn\'t check that username. Try again.';

  @override
  String get editProfileFailed => 'Couldn\'t save your changes.';

  @override
  String get editProfileGuest => 'Sign in to edit your profile.';

  @override
  String get editProfileLoading => 'Loading your profile…';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get friendsFriendCodeLabel => 'Your Friend Code';

  @override
  String get friendsCopy => 'Copy';

  @override
  String get friendsShare => 'Share';

  @override
  String get friendsCopied => 'Friend code copied';

  @override
  String friendsShareMessage(String code) {
    return 'Add me on Rattha! My friend code is $code.';
  }

  @override
  String get friendsAddByCodeHint => 'Enter friend code...';

  @override
  String get friendsAdd => 'Add';

  @override
  String friendsPendingHeading(int count) {
    return 'Pending Requests ($count)';
  }

  @override
  String friendsFriendsHeading(int count) {
    return 'Friends ($count)';
  }

  @override
  String get friendsEmpty => 'No friends yet. Share your code to get started.';

  @override
  String get friendsAccept => 'Accept';

  @override
  String get friendsDecline => 'Decline';

  @override
  String get friendsRequestSent => 'Friend request sent';

  @override
  String get friendsErrorNotFound => 'No user has that friend code.';

  @override
  String get friendsErrorAlreadyFriends => 'You\'re already friends.';

  @override
  String get friendsErrorYourself => 'That\'s your own code.';

  @override
  String get friendsErrorBlocked => 'This user isn\'t available.';

  @override
  String get friendsErrorInvalidCode =>
      'Friend codes are 8 letters and numbers.';

  @override
  String get friendsErrorNoRequest => 'That request is no longer available.';

  @override
  String get friendsErrorNetwork =>
      'Couldn\'t reach Rattha. Check your connection.';

  @override
  String get friendsErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get friendsGuestTitle => 'Friends are online';

  @override
  String get friendsGuestBody =>
      'Sign in to add friends by code and see them on your leaderboard.';

  @override
  String get friendsGuestCta => 'Sign in';

  @override
  String get friendsCodeFailed => 'Couldn\'t load your friend code.';

  @override
  String get otherProfileUnavailableTitle => 'Profile unavailable';

  @override
  String get otherProfileTitle => 'Profile';

  @override
  String get otherProfileUnavailableBody => 'This user can\'t be shown.';

  @override
  String otherProfileLevelJoined(int level, String date) {
    return 'Level $level · Joined $date';
  }

  @override
  String otherProfileBestStreak(int days) {
    return 'Best $days days';
  }

  @override
  String get otherProfileCardsReviewed => 'Cards reviewed';

  @override
  String get otherProfileShowcase => 'Showcase Badges';

  @override
  String get otherProfileEmptyShowcase => 'No badges showcased yet.';

  @override
  String get otherProfileAddFriend => 'Add friend';

  @override
  String get otherProfileRemoveFriend => 'Remove friend';

  @override
  String get otherProfileAccept => 'Accept request';

  @override
  String get otherProfileMenu => 'More';

  @override
  String get otherProfileReport => 'Report';

  @override
  String get otherProfileBlock => 'Block';

  @override
  String get otherProfileLoadFailed => 'Couldn\'t load this profile.';

  @override
  String get otherProfileFriendRemoved => 'Friend removed';

  @override
  String get otherProfileFriendAdded => 'Friend request sent';

  @override
  String reportTitle(String username) {
    return 'Report @$username';
  }

  @override
  String get reportReasonOffensive => 'Offensive username';

  @override
  String get reportReasonCheating => 'Cheating';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNoteLabel => 'Optional note';

  @override
  String reportNoteCounter(int count) {
    return '$count / 200';
  }

  @override
  String get reportNoteHint => 'Add details...';

  @override
  String get reportNoteTooLong => 'Keep the note under 200 characters.';

  @override
  String get reportCancel => 'Cancel';

  @override
  String get reportSubmit => 'Submit';

  @override
  String get reportThanks => 'Thanks for the report.';

  @override
  String get reportFailed => 'Couldn\'t send the report.';

  @override
  String blockTitle(String username) {
    return 'Block @$username?';
  }

  @override
  String get blockBody => 'Hides you both ways. Unblock in Settings.';

  @override
  String get blockCancel => 'Cancel';

  @override
  String get blockConfirm => 'Block';

  @override
  String blockDone(String username) {
    return 'Blocked @$username. Unblock in Settings.';
  }

  @override
  String get blockFailed => 'Couldn\'t block this user.';

  @override
  String get blockedUsersTitle => 'Blocked Users';

  @override
  String get blockedUsersEmpty => 'You haven\'t blocked anyone.';

  @override
  String blockedUsersBlockedOn(String date) {
    return 'Blocked $date';
  }

  @override
  String get blockedUsersUnblock => 'Unblock';

  @override
  String blockedUsersUnblocked(String username) {
    return 'Unblocked @$username';
  }

  @override
  String get blockedUsersFailed => 'Couldn\'t unblock this user.';

  @override
  String get settingsBlockedUsers => 'Blocked users';
}
