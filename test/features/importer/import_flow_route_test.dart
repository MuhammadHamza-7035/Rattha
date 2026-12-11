import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/app.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/features/home/presentation/screens/home_screen.dart';
import 'package:rattha/features/onboarding/data/repositories/shared_preferences_onboarding_repository.dart';
import 'package:rattha/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home → import → preview → create → success', (tester) async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesOnboardingRepository.onboardingCompleteKey: true,
    });
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RatthaApp()),
    );
    await tester.pump();
    await tester.pump(
      kSplashMinimumDuration + const Duration(milliseconds: 50),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Import Cards'), findsOneWidget);

    await tester.tap(find.text('Go to Paste / Pick File'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      File('test/fixtures/sample.md').readAsStringSync(),
    );
    await tester.tap(find.text('Preview Import'));
    await tester.pumpAndSettle();

    expect(find.text('3 cards OK'), findsOneWidget);
    expect(find.text('1 needs fixing'), findsOneWidget);

    final editChip = find.ancestor(
      of: find.text('Edit'),
      matching: find.byType(RChip),
    );
    await tester.ensureVisible(editChip);
    await tester.pumpAndSettle();
    await tester.tap(editChip);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(1),
      'A negative cycle reaches the same vertex after V relaxations.',
    );
    await tester.tap(find.text('Save card'));
    await tester.pumpAndSettle();

    expect(find.text('4 cards OK'), findsOneWidget);
    expect(find.text('1 needs fixing'), findsNothing);

    await tester.tap(find.text('Create Deck'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Deck ready to roll! 🎉'), findsOneWidget);
    expect(find.text('4 cards added'), findsOneWidget);
  });
}
