import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rattha/core/router/app_shell.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/features/home/presentation/screens/home_screen.dart';
import 'package:rattha/features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/notification_permission_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:rattha/features/profile/presentation/screens/profile_screen.dart';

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
