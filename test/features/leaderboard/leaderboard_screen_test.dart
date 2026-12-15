import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_repository.dart';
import 'package:rattha/features/leaderboard/leaderboard_providers.dart';
import 'package:rattha/features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'package:rattha/l10n/app_localizations.dart';

void main() {
  const me = AuthAccount(uid: 'me');

  Future<void> pumpScreen(
    WidgetTester tester, {
    required List<Override> overrides,
    bool largeText = false,
  }) async {
    final container = ProviderContainer(overrides: overrides);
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
          home: const LeaderboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('guests see the sign-in-required state (screen 22)', (
    tester,
  ) async {
    await pumpScreen(tester, overrides: const []);

    expect(find.text('Leaderboard'), findsOneWidget);
    expect(find.text('Compete with friends & track XP'), findsOneWidget);
    expect(find.text('Sign in to unlock'), findsOneWidget);
    expect(find.text('Friends'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed-in users see podium, rows and pinned rank', (
    tester,
  ) async {
    final repository = _FakeLeaderboardRepository(
      entries: [
        _entry('u1', xp: 4000),
        _entry('u2', xp: 3000),
        _entry('u3', xp: 2000),
        _entry('u4', xp: 1000),
      ],
      rank: LeaderboardRank(rank: 5, entry: _entry('me', xp: 500)),
    );

    await pumpScreen(
      tester,
      overrides: [
        authStateProvider.overrideWith((ref) => Stream.value(me)),
        leaderboardRepositoryProvider.overrideWithValue(repository),
      ],
    );

    expect(find.text('@u1'), findsOneWidget);
    expect(find.text('@u2'), findsOneWidget);
    expect(find.text('@u3'), findsOneWidget);
    expect(find.text('@u4'), findsOneWidget);
    expect(find.text('You (@me)'), findsOneWidget);
    expect(find.text('#5'), findsOneWidget);
    expect(find.text('Weekly · XP'), findsOneWidget);
    expect(repository.requests.single.scope, LeaderboardScope.friends);
    expect(repository.requests.single.period, LeaderboardPeriod.weekly);
    expect(repository.requests.single.rankBy, RankBy.xp);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the single filter button changes period and metric', (
    tester,
  ) async {
    final repository = _FakeLeaderboardRepository(
      entries: [
        _entry('u1', xp: 4000),
        _entry('u2', xp: 3000),
        _entry('u3', xp: 2000),
      ],
      rank: LeaderboardRank(rank: 4, entry: _entry('me', xp: 500)),
    );

    await pumpScreen(
      tester,
      overrides: [
        authStateProvider.overrideWith((ref) => Stream.value(me)),
        leaderboardRepositoryProvider.overrideWithValue(repository),
      ],
    );

    await tester.tap(find.text('Weekly · XP'));
    await tester.pumpAndSettle();
    expect(find.text('Filter leaderboard'), findsOneWidget);

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('Daily · Cards'), findsOneWidget);
    expect(repository.requests.last.period, LeaderboardPeriod.daily);
    expect(repository.requests.last.rankBy, RankBy.cards);

    await tester.tap(find.text('Global'));
    await tester.pumpAndSettle();
    expect(repository.requests.last.scope, LeaderboardScope.global);
  });

  testWidgets('leaderboard does not overflow at 1.3 text scale', (
    tester,
  ) async {
    await pumpScreen(tester, overrides: const [], largeText: true);

    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an offline state when leaderboard reads fail offline', (
    tester,
  ) async {
    final repository = _FakeLeaderboardRepository(
      entries: const [],
      rank: null,
      failure: LeaderboardFailure.offline,
    );
    await pumpScreen(
      tester,
      overrides: [
        authStateProvider.overrideWith((ref) => Stream.value(me)),
        leaderboardRepositoryProvider.overrideWithValue(repository),
      ],
    );

    expect(
      find.text("Can't load the leaderboard offline. Reconnect and retry."),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

LeaderboardEntry _entry(String uid, {required int xp}) {
  return LeaderboardEntry(
    uid: uid,
    username: uid,
    avatarId: 'owl',
    xp: xp,
    cards: xp ~/ 10,
    streak: xp ~/ 100,
    timeSecs: xp,
    updatedAt: DateTime(2026, 12, 10),
  );
}

class _FakeLeaderboardRepository implements LeaderboardRepository {
  _FakeLeaderboardRepository({
    required this.entries,
    required this.rank,
    this.failure,
  });

  final List<LeaderboardEntry> entries;
  final LeaderboardRank? rank;
  final LeaderboardFailure? failure;
  final List<
    ({LeaderboardScope scope, LeaderboardPeriod period, RankBy rankBy})
  >
  requests = [];

  @override
  Future<LeaderboardPage> fetchTop({
    required LeaderboardScope scope,
    required LeaderboardPeriod period,
    required RankBy rankBy,
    LeaderboardCursor? cursor,
    int limit = 50,
    bool Function(String uid)? isBlocked,
  }) async {
    requests.add((scope: scope, period: period, rankBy: rankBy));
    if (failure case final failure?) {
      throw LeaderboardException(failure);
    }
    return LeaderboardPage(entries: entries);
  }

  @override
  Future<LeaderboardRank?> fetchMyRank({
    required LeaderboardScope scope,
    required LeaderboardPeriod period,
    required RankBy rankBy,
    bool Function(String uid)? isBlocked,
  }) async {
    return rank;
  }

  @override
  Future<void> publishProgress(
    LeaderboardProgressDelta delta, {
    DateTime? at,
  }) async {}
}
