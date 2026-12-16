import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rattha/core/router/app_shell.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/features/auth/presentation/screens/account_screen.dart';
import 'package:rattha/features/auth/presentation/screens/create_profile_screen.dart';
import 'package:rattha/features/auth/presentation/screens/email_auth_screen.dart';
import 'package:rattha/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:rattha/features/decks/presentation/screens/card_edit_screen.dart';
import 'package:rattha/features/decks/presentation/screens/deck_detail_screen.dart';
import 'package:rattha/features/decks/presentation/screens/deck_settings_screen.dart';
import 'package:rattha/features/backup/presentation/backup_restore_screen.dart';
import 'package:rattha/features/friends/presentation/screens/blocked_users_screen.dart';
import 'package:rattha/features/friends/presentation/screens/friends_screen.dart';
import 'package:rattha/features/friends/presentation/screens/other_profile_screen.dart';
import 'package:rattha/features/home/presentation/screens/home_screen.dart';
import 'package:rattha/features/importer/presentation/screens/import_fix_card_screen.dart';
import 'package:rattha/features/importer/presentation/screens/import_input_screen.dart';
import 'package:rattha/features/importer/presentation/screens/import_preview_screen.dart';
import 'package:rattha/features/importer/presentation/screens/import_start_screen.dart';
import 'package:rattha/features/importer/presentation/screens/import_success_screen.dart';
import 'package:rattha/features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/notification_permission_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:rattha/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:rattha/features/profile/presentation/screens/profile_screen.dart';
import 'package:rattha/features/study/domain/session_rewards.dart';
import 'package:rattha/features/study/presentation/nothing_due_screen.dart';
import 'package:rattha/features/study/presentation/session_summary_screen.dart';
import 'package:rattha/features/study/presentation/study_screen.dart';
import 'package:rattha/features/settings/presentation/settings_screen.dart';

/// The app router. Only the P02 screens exist so far; constants for the
/// remaining screens live in `routes.dart`.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutePaths.splash,
    routes: [
      GoRoute(
        path: AppRoutePaths.splash,
        name: AppRouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.welcome,
        name: AppRouteNames.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.notificationPermission,
        name: AppRouteNames.notificationPermission,
        builder: (context, state) => const NotificationPermissionScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.emailAuth,
        name: AppRouteNames.emailAuth,
        builder: (context, state) => const EmailAuthScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.forgotPassword,
        name: AppRouteNames.forgotPassword,
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.extra is String ? state.extra! as String : '',
        ),
      ),
      GoRoute(
        path: AppRoutePaths.createProfile,
        name: AppRouteNames.createProfile,
        builder: (context, state) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.account,
        name: AppRouteNames.account,
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.editProfile,
        name: AppRouteNames.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.friends,
        name: AppRouteNames.friends,
        builder: (context, state) => const FriendsScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.otherProfile,
        name: AppRouteNames.otherProfile,
        builder: (context, state) =>
            OtherProfileScreen(userId: state.pathParameters['userId']!),
      ),
      GoRoute(
        path: AppRoutePaths.blockedUsers,
        name: AppRouteNames.blockedUsers,
        builder: (context, state) => const BlockedUsersScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.importStart,
        name: AppRouteNames.importStart,
        builder: (context, state) => const ImportStartScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.importInput,
        name: AppRouteNames.importInput,
        builder: (context, state) => const ImportInputScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.importPreview,
        name: AppRouteNames.importPreview,
        builder: (context, state) => const ImportPreviewScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.importFixCard,
        name: AppRouteNames.importFixCard,
        builder: (context, state) => ImportFixCardScreen(
          target: state.extra is ImportFixTarget
              ? state.extra! as ImportFixTarget
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutePaths.importSuccess,
        name: AppRouteNames.importSuccess,
        builder: (context, state) => const ImportSuccessScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.deckDetail,
        name: AppRouteNames.deckDetail,
        builder: (context, state) =>
            DeckDetailScreen(deckId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutePaths.deckSettings,
        name: AppRouteNames.deckSettings,
        builder: (context, state) =>
            DeckSettingsScreen(deckId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutePaths.cardDetail,
        name: AppRouteNames.cardDetail,
        builder: (context, state) =>
            CardEditScreen(cardId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutePaths.study,
        name: AppRouteNames.study,
        builder: (context, state) {
          final deck = state.uri.queryParameters['deck'];
          final mode = state.uri.queryParameters['mode'];
          final tag = mode == 'tag' ? state.uri.queryParameters['tag'] : null;
          return StudyScreen(
            deckId: deck == null || deck == 'all' ? null : deck,
            tag: tag == null || tag.isEmpty ? null : tag,
            anyway: state.uri.queryParameters['anyway'] == 'true',
            quick: mode == 'quick',
          );
        },
      ),
      GoRoute(
        path: AppRoutePaths.studySummary,
        name: AppRouteNames.studySummary,
        builder: (context, state) {
          return SessionSummaryScreen(
            goalHit: state.uri.queryParameters['goalHit'] == 'true',
            rewards: state.extra is SessionRewards
                ? state.extra! as SessionRewards
                : SessionRewards.empty,
          );
        },
      ),
      GoRoute(
        path: AppRoutePaths.nothingDue,
        name: AppRouteNames.nothingDue,
        builder: (context, state) {
          final deck = state.uri.queryParameters['deck'];
          final tag = state.uri.queryParameters['tag'];
          return NothingDueScreen(
            deckId: deck == null || deck == 'all' ? null : deck,
            tag: tag == null || tag.isEmpty ? null : tag,
          );
        },
      ),
      GoRoute(
        path: AppRoutePaths.stats,
        name: AppRouteNames.stats,
        builder: (context, state) => const ProfileStatsScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.badges,
        name: AppRouteNames.badges,
        builder: (context, state) => const BadgesGalleryScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.settings,
        name: AppRouteNames.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.backupRestore,
        name: AppRouteNames.backupRestore,
        builder: (context, state) => const BackupRestoreScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.legalText,
        name: AppRouteNames.legalText,
        builder: (context, state) =>
            LegalTextScreen(document: state.pathParameters['document']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.home,
                name: AppRouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.leaderboard,
                name: AppRouteNames.leaderboard,
                builder: (context, state) => const LeaderboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.profile,
                name: AppRouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
