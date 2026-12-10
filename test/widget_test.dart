import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/app.dart';
import 'package:rattha/core/widgets/r_bottom_nav.dart';
import 'package:rattha/features/home/presentation/screens/home_screen.dart';
import 'package:rattha/features/onboarding/data/repositories/shared_preferences_onboarding_repository.dart';
import 'package:rattha/features/onboarding/presentation/screens/notification_permission_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:rattha/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: RatthaApp()));
  await tester.pump();
}

Future<void> _finishSplash(WidgetTester tester) async {
  await tester.pump(kSplashMinimumDuration + const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

Finder _navLabel(String label) =>
    find.descendant(of: find.byType(RBottomNav), matching: find.text(label));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('first run shows splash then welcome', (tester) async {
    await _pumpApp(tester);

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Rattha'), findsOneWidget);

    await _finishSplash(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Turn notes into lasting memory.'), findsOneWidget);
  });

  testWidgets('guest path: welcome → permission → home with 3 tabs', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _finishSplash(tester);

    await tester.tap(find.text('Skip for now (Guest mode)'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationPermissionScreen), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(RBottomNav), findsOneWidget);
    expect(tester.widget<RBottomNav>(find.byType(RBottomNav)).currentIndex, 0);

    await tester.tap(_navLabel('Leaderboard'));
    await tester.pumpAndSettle();
    expect(tester.widget<RBottomNav>(find.byType(RBottomNav)).currentIndex, 1);

    await tester.tap(_navLabel('Profile'));
    await tester.pumpAndSettle();
    expect(tester.widget<RBottomNav>(find.byType(RBottomNav)).currentIndex, 2);
  });

  testWidgets('returning user skips onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesOnboardingRepository.onboardingCompleteKey: true,
    });

    await _pumpApp(tester);
    await _finishSplash(tester);

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('enable reminders still reaches home when the OS declines', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _finishSplash(tester);
    await tester.tap(find.text('Skip for now (Guest mode)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enable reminders'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getBool(
        SharedPreferencesOnboardingRepository.onboardingCompleteKey,
      ),
      isTrue,
    );
    expect(
      prefs.getBool(SharedPreferencesOnboardingRepository.guestModeKey),
      isTrue,
    );
  });

  testWidgets('second launch after finishing onboarding lands on home', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _finishSplash(tester);
    await tester.tap(find.text('Skip for now (Guest mode)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await _pumpApp(tester);
    await _finishSplash(tester);

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
