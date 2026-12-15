import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/features/decks/data/decks_local_repository.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/features/study/presentation/nothing_due_screen.dart';
import 'package:rattha/features/study/presentation/session_summary_screen.dart';
import 'package:rattha/features/study/presentation/study_screen.dart';
import 'package:rattha/features/study/presentation/study_session_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

class _FakeSettingsRepository implements SettingsRepository {
  bool haptics = false;
  int textSize = 0;
  int goal = 20;

  @override
  Future<bool> isHapticsEnabled() async => haptics;

  @override
  Future<void> setHapticsEnabled(bool enabled) async => haptics = enabled;

  @override
  Future<int> cardTextSizeIndex() async => textSize;

  @override
  Future<void> setCardTextSizeIndex(int index) async => textSize = index;

  @override
  Future<int> dailyGoal() async => goal;

  @override
  Future<void> setDailyGoal(int cards) async => goal = cards;
}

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
    String? hint,
    List<String> tags = const [],
  }) {
    final now = DateTime.now();
    return cards.addNote(
      Note(
        id: id,
        deckId: deckId,
        question: question,
        answer: answer,
        hint: hint,
        tags: tags,
        reversed: false,
        createdAt: now,
        updatedAt: now,
        contentHash: 'hash:$id',
      ),
    );
  }

  Future<(ProviderContainer, Deck)> pumpStudy(
    WidgetTester tester, {
    required Future<Deck> Function() seed,
    bool largeText = false,
  }) async {
    final deck = await seed();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      ],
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
          builder: (context, child) => largeText
              ? MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                )
              : child!,
          home: StudyScreen(deckId: deck.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (container, deck);
  }

  Future<ProviderContainer> pumpRoutedStudy(
    WidgetTester tester,
    Deck deck,
  ) async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '${AppRoutePaths.study}?deck=${deck.id}',
      routes: [
        GoRoute(
          path: AppRoutePaths.study,
          name: AppRouteNames.study,
          builder: (context, state) => StudyScreen(
            deckId: state.uri.queryParameters['deck'],
            anyway: state.uri.queryParameters['anyway'] == 'true',
          ),
        ),
        GoRoute(
          path: AppRoutePaths.nothingDue,
          name: AppRouteNames.nothingDue,
          builder: (context, state) => const NothingDueScreen(),
        ),
        GoRoute(
          path: AppRoutePaths.studySummary,
          name: AppRouteNames.studySummary,
          builder: (context, state) => SessionSummaryScreen(
            goalHit: state.uri.queryParameters['goalHit'] == 'true',
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: paperTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<Deck> seedTwoCards() async {
    final deck = await decks.create('Algorithms');
    await addCard(
      deck.id,
      id: 'first',
      question: 'What does BFS stand for?',
      answer: 'Breadth-first search.',
      tags: const ['graphs'],
    );
    await addCard(
      deck.id,
      id: 'second',
      question: 'What is a stack?',
      answer: 'Last in, first out.',
      tags: const ['structures'],
    );
    return deck;
  }

  testWidgets('flipping the card reveals the four rating buttons', (
    tester,
  ) async {
    await pumpStudy(tester, seed: seedTwoCards);

    expect(find.text('Show Answer'), findsOneWidget);
    expect(find.text('Good'), findsNothing);

    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();

    expect(find.text('Again'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Show Answer'), findsNothing);
  });

  testWidgets('rating a card advances to the next card', (tester) async {
    final (container, _) = await pumpStudy(tester, seed: seedTwoCards);
    final firstQuestion = container
        .read(studySessionNotifierProvider)
        .note!
        .question;

    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();

    expect(find.text(firstQuestion), findsNothing);
    expect(container.read(studySessionNotifierProvider).currentCard, isNotNull);
    expect(
      container.read(studySessionNotifierProvider).note!.question,
      isNot(firstQuestion),
    );
  });

  testWidgets('undo restores the previous card', (tester) async {
    final (container, _) = await pumpStudy(tester, seed: seedTwoCards);
    final firstQuestion = container
        .read(studySessionNotifierProvider)
        .note!
        .question;

    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    expect(find.text(firstQuestion), findsNothing);

    await tester.tap(find.byIcon(Icons.undo));
    await tester.pumpAndSettle();

    expect(find.text(firstQuestion), findsOneWidget);
    expect(container.read(studySessionNotifierProvider).answeredCount, 0);
  });

  testWidgets('the hint toggles on and off', (tester) async {
    final deck = await decks.create('Algorithms');
    await addCard(
      deck.id,
      id: 'hinted',
      question: 'How do you start BFS?',
      answer: 'Put the start node in a deque.',
      hint: 'Use a deque and a visited set.',
    );

    await pumpStudy(tester, seed: () async => deck);

    expect(find.textContaining('Use a deque'), findsNothing);

    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Use a deque'), findsOneWidget);
    expect(find.text('Hide hint'), findsOneWidget);

    await tester.tap(find.text('Hide hint'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Use a deque'), findsNothing);
  });

  testWidgets('the overflow menu has exactly the three allowed actions', (
    tester,
  ) async {
    await pumpStudy(tester, seed: seedTwoCards);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuItem<String>), findsNWidgets(3));
    expect(find.text('A+ Text size'), findsOneWidget);
    expect(find.text('Suspend'), findsOneWidget);
    expect(find.text('Edit card'), findsOneWidget);
    // Forbidden P09 controls are not part of the menu.
    expect(find.textContaining('Urdu'), findsNothing);
    expect(find.textContaining('Cloze'), findsNothing);
    expect(find.textContaining('RTL'), findsNothing);
  });

  testWidgets('a long code answer stays scrollable', (tester) async {
    final deck = await decks.create('Algorithms');
    final code = List.generate(
      40,
      (index) => 'final value$index = compute($index);',
    ).join('\n');
    await addCard(
      deck.id,
      id: 'long',
      question: 'Show the long implementation.',
      answer: '```dart\n$code\n```',
    );

    await pumpStudy(tester, seed: () async => deck);
    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();

    final scrollView = tester.widget<SingleChildScrollView>(
      find.byKey(const Key('study-card-scroll')),
    );
    final controller = scrollView.controller!;
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.drag(
      find.byKey(const Key('study-card-scroll')),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the last answer opens the session summary', (tester) async {
    final deck = await decks.create('Algorithms');
    await addCard(
      deck.id,
      id: 'only',
      question: 'What is FSRS?',
      answer: 'A spaced-repetition scheduler.',
    );
    await pumpRoutedStudy(tester, deck);

    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();

    expect(find.byType(SessionSummaryScreen), findsOneWidget);
    expect(find.text('Session complete!'), findsOneWidget);
    expect(find.text('Cards done'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('+37 XP'), findsOneWidget);
  });

  testWidgets('an empty queue opens the nothing-due screen', (tester) async {
    final deck = await decks.create('Algorithms');
    await pumpRoutedStudy(tester, deck);

    expect(find.byType(NothingDueScreen), findsOneWidget);
    expect(find.text('All caught up!'), findsOneWidget);
    expect(find.text('Study anyway'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });

  testWidgets('study screen does not overflow at 1.3 text scale', (
    tester,
  ) async {
    await pumpStudy(tester, seed: seedTwoCards, largeText: true);

    expect(tester.takeException(), isNull);
  });
}
