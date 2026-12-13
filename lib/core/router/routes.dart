/// Stable names and paths for every Rattha screen.
///
/// All 32 screens are declared here up front so later prompts only add the
/// route builders. Screens that are dialogs still get a name so they can be
/// opened by name later.
abstract final class AppRouteNames {
  static const splash = 'splash';
  static const welcome = 'welcome';
  static const emailAuth = 'email-auth';
  static const forgotPassword = 'forgot-password';
  static const createProfile = 'create-profile';
  static const notificationPermission = 'notification-permission';
  static const home = 'home';
  static const importStart = 'import-start';
  static const importInput = 'import-input';
  static const importPreview = 'import-preview';
  static const importFixCard = 'import-fix-card';
  static const importNameDeck = 'import-name-deck';
  static const importSameName = 'import-same-name';
  static const importSuccess = 'import-success';
  static const deckDetail = 'deck-detail';
  static const cardDetail = 'card-detail';
  static const deckSettings = 'deck-settings';
  static const study = 'study';
  static const studySummary = 'study-summary';
  static const nothingDue = 'nothing-due';
  static const leaderboard = 'leaderboard';
  static const leaderboardSignIn = 'leaderboard-sign-in';
  static const profile = 'profile';
  static const editProfile = 'edit-profile';
  static const stats = 'stats';
  static const badges = 'badges';
  static const friends = 'friends';
  static const otherProfile = 'other-profile';
  static const settings = 'settings';
  static const account = 'account';
  static const blockedUsers = 'blocked-users';
  static const backupRestore = 'backup-restore';
  static const legalText = 'legal-text';
}

/// Paths for every Rattha screen. Dynamic screens carry their ids as params.
abstract final class AppRoutePaths {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const emailAuth = '/auth/email';
  static const forgotPassword = '/auth/forgot-password';
  static const createProfile = '/auth/create-profile';
  static const notificationPermission = '/notif-permission';
  static const home = '/home';
  static const importStart = '/import';
  static const importInput = '/import/input';
  static const importPreview = '/import/preview';
  static const importFixCard = '/import/fix-card';
  static const importNameDeck = '/import/name-deck';
  static const importSameName = '/import/same-name';
  static const importSuccess = '/import/success';
  static const deckDetail = '/deck/:id';
  static const cardDetail = '/card/:id';
  static const deckSettings = '/deck/:id/settings';
  static const study = '/study';
  static const studySummary = '/study/summary';
  static const nothingDue = '/study/nothing-due';
  static const leaderboard = '/leaderboard';
  static const leaderboardSignIn = '/leaderboard/sign-in';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const stats = '/profile/stats';
  static const badges = '/profile/badges';
  static const friends = '/profile/friends';
  static const otherProfile = '/users/:userId';
  static const settings = '/settings';
  static const account = '/settings/account';
  static const blockedUsers = '/settings/blocked';
  static const backupRestore = '/settings/backup';
  static const legalText = '/settings/legal/:document';
}
