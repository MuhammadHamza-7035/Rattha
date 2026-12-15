import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/gamification/domain/gamification_summary.dart';
import 'package:rattha/features/gamification/domain/streak.dart';
import 'package:rattha/features/gamification/gamification_providers.dart';
import 'package:rattha/features/home/presentation/screens/home_screen.dart';
import 'package:rattha/features/importer/data/drift_import_repository.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rattha/features/onboarding/onboarding_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

class _FakeDeckRepository implements DeckRepository {
  _FakeDeckRepository(this.nodes);

  final List<DeckTreeNode> nodes;

  @override
  Stream<List<DeckTreeNode>> watchTree() => Stream.value(nodes);

  @override
  Future<Deck> create(String name, {String? parentId}) =>
      throw UnimplementedError();

  @override
  Future<void> rename(String deckId, String name) => throw UnimplementedError();

  @override
  Future<void> delete(String deckId) => throw UnimplementedError();

  @override
  Future<DeckSettings> getEffectiveSettings(String deckId) =>
      throw UnimplementedError();

  @override
  Future<void> updateSettings(String deckId, DeckSettings settings) =>
      throw UnimplementedError();
}

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({required this.guest});

  final bool guest;

  @override
  Future<bool> isOnboardingComplete() async => true;

  @override
  Future<void> completeOnboarding() async {}

  @override
  Future<bool> isGuestMode() async => guest;

  @override
  Future<void> setGuestMode({required bool guest}) async {}
}

class _FakeGamificationSummaryRepository
    implements GamificationSummaryRepository {
  _FakeGamificationSummaryRepository(this.summary);

  final GamificationSummary summary;

  @override
  Future<GamificationSummary> getSummary() async => summary;

  @override
  Future<List<StreakEvent>> resolvePendingStreak(DateTime now) async =>
      const [];
}

DeckTreeNode _node(
  String id,
  String name, {
  String? parentId,
  int due = 0,
  int fresh = 0,
  int learning = 0,
  List<DeckTreeNode> children = const [],
}) {
  return DeckTreeNode(
    deck: Deck(
      id: id,
      parentId: parentId,
      name: name,
      path: name,
      createdAt: DateTime(2026, 1, 1),
    ),
    dueCount: due,
    newCount: fresh,
    learningCount: learning,
    children: children,
  );
}

const _signedInSummary = GamificationSummary(
  level: 12,
  xpInLevel: 1640,
  xpForNextLevel: 2000,
  streakDays: 14,
  dailyGoalDone: 24,
  dailyGoalTarget: 30,
);

void main() {
  ProviderContainer buildContainer({
    required List<DeckTreeNode> nodes,
    bool guest = false,
    GamificationSummary summary = _signedInSummary,
  }) {
    return ProviderContainer(
      overrides: [
        deckRepositoryProvider.overrideWithValue(_FakeDeckRepository(nodes)),
        onboardingRepositoryProvider.overrideWithValue(
          _FakeOnboardingRepository(guest: guest),
        ),
        gamificationSummaryRepositoryProvider.overrideWithValue(
          _FakeGamificationSummaryRepository(summary),
        ),
      ],
    );
  }

  Future<void> pumpHome(
    WidgetTester tester, {
    required List<DeckTreeNode> nodes,
    bool guest = false,
    GamificationSummary summary = _signedInSummary,
    bool largeText = false,
  }) async {
    final container = buildContainer(
      nodes: nodes,
      guest: guest,
      summary: summary,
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final nestedTree = [
    _node(
      'cs',
      'Computer Science',
      due: 111,
      fresh: 112,
      learning: 113,
      children: [
        _node('ds', 'Data Structures', parentId: 'cs', due: 114, fresh: 115),
        _node('algo', 'Algorithms', parentId: 'cs', due: 116, learning: 117),
      ],
    ),
    _node('bio', 'Biology', due: 118),
  ];

  testWidgets('deck tree renders nested decks and their counts', (
    tester,
  ) async {
    await pumpHome(tester, nodes: nestedTree);

    expect(find.text('Computer Science'), findsOneWidget);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('Data Structures'), findsNothing);

    // Study all due sums the root decks (counts already include descendants).
    expect(find.text('Study all due (229)'), findsOneWidget);

    expect(find.text('111'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(find.text('113'), findsOneWidget);
    expect(find.text('118'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('Algorithms'), findsOneWidget);
    expect(find.text('114'), findsOneWidget);
    expect(find.text('116'), findsOneWidget);
    expect(find.text('117'), findsOneWidget);
    expect(find.byIcon(Icons.expand_more), findsOneWidget);
  });

  testWidgets('guest sees the sign-in banner instead of level and XP', (
    tester,
  ) async {
    await pumpHome(tester, nodes: nestedTree, guest: true);

    expect(find.text('Guest mode'), findsOneWidget);
    expect(find.text('Sign in to unlock XP & leaderboards'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('Lvl'), findsNothing);
    expect(find.textContaining('XP'), findsOneWidget);
    // Still greets the guest and shows the streak.
    expect(find.text('Hi there'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
  });

  testWidgets('signed-in home shows level, XP track and daily goal', (
    tester,
  ) async {
    await pumpHome(tester, nodes: nestedTree);

    expect(find.text('Lvl 12'), findsOneWidget);
    expect(find.text('1,640 / 2,000 XP'), findsOneWidget);
    expect(find.text('360 to Lvl 13'), findsOneWidget);
    expect(find.text('24/30'), findsOneWidget);
    expect(find.text('Guest mode'), findsNothing);
  });

  testWidgets('clean install shows the first-run empty state', (tester) async {
    await pumpHome(tester, nodes: const []);

    expect(find.text('No decks yet!'), findsOneWidget);
    expect(find.text('Import your first Markdown deck'), findsOneWidget);
    expect(find.textContaining('Study all due'), findsNothing);
  });

  testWidgets('an imported deck shows up in the live tree', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        onboardingRepositoryProvider.overrideWithValue(
          _FakeOnboardingRepository(guest: false),
        ),
        gamificationSummaryRepositoryProvider.overrideWithValue(
          _FakeGamificationSummaryRepository(_signedInSummary),
        ),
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No decks yet!'), findsOneWidget);

    // Import through the real P05/P06 pipeline into the in-memory database.
    final preview = const ParseImport()(
      '# Algorithms\nQ: What is BFS?\nA: Breadth-first search',
    );
    expect(preview.okCount, 1);
    await CommitImport(DriftImportRepository(database))(
      preview,
      const ImportOptions(),
    );
    await tester.pumpAndSettle();

    expect(find.text('No decks yet!'), findsNothing);
    expect(find.text('Algorithms'), findsOneWidget);
    // Imported cards are new, nothing is due yet.
    expect(find.text('Study all due (0)'), findsOneWidget);
  });

  testWidgets('renders in all three surface themes', (tester) async {
    final themes = {
      'paper': paperTheme,
      'slate': slateTheme,
      'sepia': sepiaTheme,
    };

    for (final entry in themes.entries) {
      final container = buildContainer(nodes: nestedTree);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: entry.value,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Computer Science'), findsOneWidget, reason: entry.key);
      expect(tester.takeException(), isNull, reason: entry.key);
    }
  });

  testWidgets('the + button opens the import route', (tester) async {
    final container = buildContainer(nodes: nestedTree);
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/import',
          builder: (context, state) =>
              const Scaffold(body: Text('import-route')),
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

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('import-route'), findsOneWidget);
  });

  testWidgets('home does not overflow at 1.3 text scale', (tester) async {
    await pumpHome(tester, nodes: nestedTree, largeText: true);

    expect(tester.takeException(), isNull);
  });

  testWidgets('home deck tree handles 50 decks', (tester) async {
    await pumpHome(
      tester,
      nodes: [
        for (var index = 0; index < 50; index++)
          _node('deck-$index', 'Deck $index'),
      ],
    );

    expect(find.text('Deck 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
