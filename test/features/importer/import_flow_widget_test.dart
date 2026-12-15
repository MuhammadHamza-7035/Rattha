import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/features/importer/data/drift_import_repository.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/importer/importer_providers.dart';
import 'package:rattha/features/importer/presentation/import_session_notifier.dart';
import 'package:rattha/features/importer/presentation/screens/import_preview_screen.dart';
import 'package:rattha/features/importer/presentation/screens/import_success_screen.dart';
import 'package:rattha/l10n/app_localizations.dart';

void main() {
  late ProviderContainer container;

  Future<void> pumpPreview(
    WidgetTester tester, {
    Set<String> existingNames = const {},
    String? source,
    bool largeText = false,
  }) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    container = ProviderContainer(
      overrides: [
        importRepositoryProvider.overrideWithValue(
          DriftImportRepository(database),
        ),
        existingRootDeckNamesProvider.overrideWith(
          (ref) => Stream.value(existingNames),
        ),
      ],
    );
    addTearDown(container.dispose);

    final markdown =
        source ?? File('test/fixtures/sample.md').readAsStringSync();
    await container
        .read(importSessionNotifierProvider.notifier)
        .setText(markdown);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: paperTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => largeText
              ? MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                )
              : child!,
          home: const ImportPreviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('preview shows the sample counts and deck tree', (tester) async {
    await pumpPreview(tester);

    expect(find.text('3 cards OK'), findsOneWidget);
    expect(find.text('1 needs fixing'), findsOneWidget);
    expect(find.text('1 duplicate found'), findsOneWidget);
    expect(find.text('Graphs'), findsOneWidget);
    expect(find.text('Sorting'), findsOneWidget);
    expect(find.text('Algorithms'), findsWidgets);
    expect(find.textContaining('A card with a missing answer'), findsOneWidget);
  });

  testWidgets('a flagged card can be deleted from the preview', (tester) async {
    await pumpPreview(tester);

    final deleteChip = find.ancestor(
      of: find.text('Delete'),
      matching: find.byType(RChip),
    );
    await tester.ensureVisible(deleteChip);
    await tester.pumpAndSettle();
    await tester.tap(deleteChip);
    await tester.pumpAndSettle();

    expect(find.textContaining('A card with a missing answer'), findsNothing);
    expect(find.text('1 needs fixing'), findsNothing);
    expect(find.text('3 cards OK'), findsOneWidget);
  });

  testWidgets('same-name dialog is asked only once per import', (tester) async {
    await pumpPreview(tester, existingNames: {'algorithms'});

    expect(find.text('"Algorithms" already exists'), findsOneWidget);

    await tester.tap(find.text('Create copy'));
    await tester.pump();
    await tester.tap(find.text('Confirm choice'));
    await tester.pumpAndSettle();

    expect(find.text('"Algorithms" already exists'), findsNothing);
    expect(
      container.read(importSessionNotifierProvider).options.sameNameDecision,
      SameNameDecision.copy,
    );

    // Rebuilds must not ask again for the same import.
    await tester.pumpAndSettle();
    expect(find.text('"Algorithms" already exists'), findsNothing);
  });

  testWidgets('asks for a name when the Markdown has no top heading', (
    tester,
  ) async {
    await pumpPreview(tester, source: 'Q: What is 2 + 2?\nA: 4');

    expect(find.text('Name your deck'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(RDialog),
        matching: find.byType(TextField),
      ),
      'Arithmetic',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Name your deck'), findsNothing);
    expect(find.text('1 card OK'), findsOneWidget);
    expect(find.text('Arithmetic'), findsWidgets);
  });

  testWidgets('creating the deck commits the good cards', (tester) async {
    await pumpPreview(tester);

    final result = await container
        .read(importSessionNotifierProvider.notifier)
        .commit();
    expect(result?.importedCards, 3);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: paperTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const ImportSuccessScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('3 cards added'), findsOneWidget);
    expect(find.text('2 sub-decks'), findsOneWidget);
    expect(find.text('1 dupe skipped'), findsOneWidget);
  });

  testWidgets('import preview does not overflow at 1.3 text scale', (
    tester,
  ) async {
    await pumpPreview(tester, largeText: true);

    expect(tester.takeException(), isNull);
  });
}
