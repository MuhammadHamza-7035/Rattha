import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/features/decks/data/decks_local_repository.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/decks/presentation/screens/card_edit_screen.dart';
import 'package:rattha/features/decks/presentation/screens/deck_detail_screen.dart';
import 'package:rattha/features/decks/presentation/screens/deck_settings_screen.dart';
import 'package:rattha/l10n/app_localizations.dart';

void main() {
  late AppDatabase database;
  late DriftDeckRepository decks;
  late DriftCardRepository cards;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    decks = DriftDeckRepository(database);
    cards = DriftCardRepository(database);
  });

  tearDown(() async => database.close());

  Future<Note> addCard(
    String deckId, {
    required String id,
    required String question,
    required String answer,
    required List<String> tags,
    bool reversed = false,
  }) {
    final now = DateTime.now();
    return cards.addNote(
      Note(
        id: id,
        deckId: deckId,
        question: question,
        answer: answer,
        tags: tags,
        reversed: reversed,
        createdAt: now,
        updatedAt: now,
        contentHash: 'hash:$id',
      ),
    );
  }

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester,
    Widget screen,
  ) async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: paperTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<Deck> seedAlgorithmsDeck() async {
    final deck = await decks.create('Algorithms');
    await addCard(
      deck.id,
      id: 'bfs',
      question: 'Time complexity of BFS?',
      answer: 'O(V + E) using an adjacency list.',
      tags: const ['graphs'],
    );
    await addCard(
      deck.id,
      id: 'quicksort',
      question: 'QuickSort worst-case pivot',
      answer: 'O(n²) when the array is sorted.',
      tags: const ['sorting'],
    );
    return deck;
  }

  testWidgets('searching the card list filters after the debounce', (
    tester,
  ) async {
    final deck = await seedAlgorithmsDeck();
    await pumpScreen(tester, DeckDetailScreen(deckId: deck.id));

    expect(find.text('Time complexity of BFS?'), findsOneWidget);
    expect(find.text('QuickSort worst-case pivot'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'quicksort');
    // The notifier only applies the query after 250 ms.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Time complexity of BFS?'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('QuickSort worst-case pivot'), findsOneWidget);
    expect(find.text('Time complexity of BFS?'), findsNothing);
  });

  testWidgets('tapping a tag chip filters the list and All restores it', (
    tester,
  ) async {
    final deck = await seedAlgorithmsDeck();
    await pumpScreen(tester, DeckDetailScreen(deckId: deck.id));

    expect(find.text('graphs'), findsOneWidget);
    expect(find.text('sorting'), findsOneWidget);

    await tester.tap(find.text('sorting'));
    await tester.pumpAndSettle();

    expect(find.text('QuickSort worst-case pivot'), findsOneWidget);
    expect(find.text('Time complexity of BFS?'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Time complexity of BFS?'), findsOneWidget);
    expect(find.text('QuickSort worst-case pivot'), findsOneWidget);
  });

  testWidgets('deleting a deck requires an explicit confirmation', (
    tester,
  ) async {
    final deck = await seedAlgorithmsDeck();
    await pumpScreen(tester, DeckDetailScreen(deckId: deck.id));

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Delete "Algorithms"?'), findsOneWidget);
    expect(find.textContaining('spaced-repetition history'), findsOneWidget);
    // Opening the sheet must not delete anything yet.
    expect(await database.select(database.decks).get(), hasLength(1));

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete "Algorithms"?'), findsNothing);
    expect(await database.select(database.decks).get(), hasLength(1));

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete deck'));
    await tester.pumpAndSettle();

    expect(await database.select(database.decks).get(), isEmpty);
    expect(await database.select(database.notes).get(), isEmpty);
    expect(await database.select(database.cards).get(), isEmpty);
  });

  testWidgets('editing a reversed card updates both directions', (
    tester,
  ) async {
    // A tall window keeps the whole form (and its action row) on screen.
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final deck = await decks.create('Algorithms');
    final note = await addCard(
      deck.id,
      id: 'pair',
      question: 'Old question',
      answer: 'Old answer',
      tags: const ['graphs'],
      reversed: true,
    );
    final cardRows = await (database.select(
      database.cards,
    )..where((row) => row.noteId.equals(note.id))).get();
    expect(cardRows, hasLength(2));
    final cardId = cardRows.first.id;

    await pumpScreen(tester, CardEditScreen(cardId: cardId));

    expect(
      find.textContaining('Editing updates both sides of this note.'),
      findsOneWidget,
    );

    // Suspend the card first; it must persist without leaving the screen.
    await tester.tap(find.text('Suspend'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final suspendedRow = await (database.select(
      database.cards,
    )..where((row) => row.id.equals(cardId))).getSingle();
    expect(suspendedRow.suspended, isTrue);
    expect(find.text('Unsuspend'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Updated question');
    await tester.tap(find.text('Save'));
    // Bounded pumps: a focused text field keeps scheduling cursor frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    final noteRow = await (database.select(
      database.notes,
    )..where((row) => row.id.equals(note.id))).getSingle();
    expect(noteRow.question, 'Updated question');
    expect(await database.select(database.cards).get(), hasLength(2));
  });

  testWidgets('an inheriting sub-deck shows its parent and offers Customize', (
    tester,
  ) async {
    final parent = await decks.create('Computer Science');
    final child = await decks.create('Algorithms', parentId: parent.id);
    await decks.updateSettings(
      parent.id,
      const DeckSettings(
        newPerDay: 12,
        maxReviewsPerDay: 80,
        shuffleNew: true,
        shuffleReviews: false,
        targetRetention: 0.9,
      ),
    );

    await pumpScreen(tester, DeckSettingsScreen(deckId: child.id));

    expect(find.text('Inherited from Computer Science'), findsOneWidget);
    expect(find.text('Customize'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);

    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();

    expect(find.text('Custom settings'), findsOneWidget);
    final childRow = await (database.select(
      database.decks,
    )..where((row) => row.id.equals(child.id))).getSingle();
    expect(childRow.settingsId, isNotNull);

    // Tapping the retention slider persists the new target immediately.
    await tester.tap(find.byType(Slider));
    await tester.pumpAndSettle();

    final settingsRow = await (database.select(
      database.deckSettingsTable,
    )..where((row) => row.id.equals(childRow.settingsId!))).getSingle();
    expect(settingsRow.targetRetention, greaterThan(0.7));
    expect(settingsRow.targetRetention, lessThan(0.9));
    expect(settingsRow.newPerDay, 12);
    expect(settingsRow.maxReviewsPerDay, 80);
  });
}
