import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/leaderboard/data/leaderboard_data_source.dart';
import 'package:rattha/features/leaderboard/data/leaderboard_repository_impl.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';

void main() {
  final clock = DateTime(2026, 12, 10, 18, 30);
  final dailyId = 'daily_2026-12-10';
  final weeklyId = 'weekly_2026-W50';
  final monthlyId = 'monthly_2026-12';
  final allTimeId = 'alltime_all';

  group('global pagination', () {
    test('pages through entries with a keyset cursor', () async {
      final source = _FakeDataSource()
        ..entries[dailyId] = [
          for (var i = 0; i < 45; i++) _entry('u$i', xp: 100 + i),
        ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final first = await repository.fetchTop(
        scope: LeaderboardScope.global,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        limit: 20,
      );
      expect(first.entries, hasLength(20));
      expect(first.entries.first.uid, 'u44');
      expect(first.entries.last.uid, 'u25');
      expect(first.nextCursor, isNotNull);

      final second = await repository.fetchTop(
        scope: LeaderboardScope.global,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        cursor: first.nextCursor,
        limit: 20,
      );
      expect(second.entries, hasLength(20));
      expect(second.entries.first.uid, 'u24');
      expect(second.entries.last.uid, 'u5');
      expect(second.nextCursor, isNotNull);

      final third = await repository.fetchTop(
        scope: LeaderboardScope.global,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        cursor: second.nextCursor,
        limit: 20,
      );
      expect(third.entries, hasLength(5));
      expect(third.nextCursor, isNull);

      final ids = [
        ...first.entries,
        ...second.entries,
        ...third.entries,
      ].map((entry) => entry.uid).toList();
      expect(ids.toSet(), hasLength(45));
      expect(ids, [for (var i = 44; i >= 0; i--) 'u$i']);
    });

    test('blocked users are filtered without breaking the cursor', () async {
      final source = _FakeDataSource()
        ..entries[dailyId] = [
          for (var i = 0; i < 25; i++) _entry('u$i', xp: 100 + i),
        ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final page = await repository.fetchTop(
        scope: LeaderboardScope.global,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        limit: 20,
        isBlocked: (uid) => uid == 'u24',
      );

      expect(page.entries, hasLength(19));
      expect(page.entries.any((entry) => entry.uid == 'u24'), isFalse);
      expect(page.nextCursor?.uid, 'u5');
    });
  });

  group('friends scope', () {
    test('chunks friend uids into groups of at most 30', () async {
      final source = _FakeDataSource();
      source.friendUidsValue = [for (var i = 0; i < 35; i++) 'f$i'];
      source.entries[dailyId] = [
        _entry('me', xp: 500),
        for (var i = 0; i < 35; i++) _entry('f$i', xp: 1000 - i),
      ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final page = await repository.fetchTop(
        scope: LeaderboardScope.friends,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        limit: 50,
      );

      expect(source.onlyUidRequests, hasLength(2));
      expect(
        source.onlyUidRequests.every((chunk) => chunk.length <= 30),
        isTrue,
      );
      expect(source.onlyUidRequests.expand((chunk) => chunk), hasLength(36));
      expect(page.entries, hasLength(36));
      expect(page.entries.first.uid, 'f0');
      expect(page.entries.last.uid, 'me');
      expect(page.nextCursor, isNull);
    });

    test('sorts in memory and honors the block hook', () async {
      final source = _FakeDataSource()..friendUidsValue = ['f1', 'f2', 'f3'];
      source.entries[dailyId] = [
        _entry('me', xp: 500),
        _entry('f1', xp: 900),
        _entry('f2', xp: 700),
        _entry('f3', xp: 300),
      ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final page = await repository.fetchTop(
        scope: LeaderboardScope.friends,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        isBlocked: (uid) => uid == 'f2',
      );

      expect(page.entries.map((entry) => entry.uid), ['f1', 'me', 'f3']);
    });

    test('paginates merged friend entries with a cursor', () async {
      final source = _FakeDataSource();
      source.friendUidsValue = [for (var i = 0; i < 24; i++) 'f$i'];
      source.entries[dailyId] = [
        _entry('me', xp: 100),
        for (var i = 0; i < 24; i++) _entry('f$i', xp: 900 - i),
      ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final first = await repository.fetchTop(
        scope: LeaderboardScope.friends,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        limit: 20,
      );
      expect(first.entries, hasLength(20));
      expect(first.nextCursor, isNotNull);

      final second = await repository.fetchTop(
        scope: LeaderboardScope.friends,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
        cursor: first.nextCursor,
        limit: 20,
      );
      expect(second.entries, hasLength(5));
      expect(second.nextCursor, isNull);
      expect({
        ...first.entries.map((entry) => entry.uid),
        ...second.entries.map((entry) => entry.uid),
      }, hasLength(25));
    });
  });

  group('own rank', () {
    test('global rank is count of greater values plus one', () async {
      final source = _FakeDataSource()
        ..entries[dailyId] = [
          _entry('a', xp: 900),
          _entry('b', xp: 800),
          _entry('c', xp: 700),
          _entry('me', xp: 500),
        ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final rank = await repository.fetchMyRank(
        scope: LeaderboardScope.global,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
      );

      expect(rank, isNotNull);
      expect(rank!.rank, 4);
      expect(rank.entry.uid, 'me');
    });

    test('friends rank only counts friends ahead', () async {
      final source = _FakeDataSource()..friendUidsValue = ['f1', 'f2', 'f3'];
      source.entries[dailyId] = [
        _entry('me', xp: 500),
        _entry('f1', xp: 900),
        _entry('f2', xp: 700),
        _entry('f3', xp: 300),
      ];
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      final rank = await repository.fetchMyRank(
        scope: LeaderboardScope.friends,
        period: LeaderboardPeriod.daily,
        rankBy: RankBy.xp,
      );

      expect(rank!.rank, 3);
    });

    test('returns null when the user has no entry', () async {
      final source = _FakeDataSource();
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      expect(
        await repository.fetchMyRank(
          scope: LeaderboardScope.global,
          period: LeaderboardPeriod.daily,
          rankBy: RankBy.xp,
        ),
        isNull,
      );
    });
  });

  group('publishProgress', () {
    test('splits capped deltas across all four period boards', () async {
      final source = _FakeDataSource();
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      await repository.publishProgress(
        const LeaderboardProgressDelta(
          xp: 4500,
          cards: 550,
          timeSecs: 3600,
          streak: 7,
        ),
        at: clock,
      );

      expect(source.writeCalls, hasLength(1));
      final writes = source.writeCalls.single;
      expect(writes, hasLength(12));
      expect(writes.map((write) => write.periodId).toSet(), {
        dailyId,
        weeklyId,
        monthlyId,
        allTimeId,
      });
      for (final periodId in [dailyId, weeklyId, monthlyId, allTimeId]) {
        final periodWrites = writes.where(
          (write) => write.periodId == periodId,
        );
        expect(
          periodWrites.fold<int>(0, (sum, write) => sum + write.delta.xp),
          4500,
        );
        expect(
          periodWrites.fold<int>(0, (sum, write) => sum + write.delta.cards),
          550,
        );
      }
      expect(
        writes.every(
          (write) =>
              write.delta.xp <= LeaderboardRepositoryImpl.maxXpPerWrite &&
              write.delta.cards <= LeaderboardRepositoryImpl.maxCardsPerWrite,
        ),
        isTrue,
      );
      expect(writes.every((write) => write.delta.streak == 7), isTrue);
      expect(writes.every((write) => write.identity.uid == 'me'), isTrue);
    });

    test('guests do not write or read identity', () async {
      final source = _FakeDataSource()..uid = null;
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      await repository.publishProgress(
        const LeaderboardProgressDelta(xp: 100, cards: 3, streak: 2),
      );

      expect(source.identityReads, 0);
      expect(source.writeCalls, isEmpty);
    });

    test('unauthenticated reads throw a typed failure', () async {
      final source = _FakeDataSource()..uid = null;
      final repository = LeaderboardRepositoryImpl(source, clock: () => clock);

      await expectLater(
        repository.fetchTop(
          scope: LeaderboardScope.global,
          period: LeaderboardPeriod.daily,
          rankBy: RankBy.xp,
        ),
        throwsA(
          isA<LeaderboardException>().having(
            (error) => error.failure,
            'failure',
            LeaderboardFailure.unauthenticated,
          ),
        ),
      );
    });
  });
}

LeaderboardEntry _entry(
  String uid, {
  required int xp,
  int cards = 0,
  int streak = 0,
  int timeSecs = 0,
}) {
  return LeaderboardEntry(
    uid: uid,
    username: uid,
    avatarId: 'owl',
    xp: xp,
    cards: cards,
    streak: streak,
    timeSecs: timeSecs,
    updatedAt: DateTime(2026, 12, 10),
  );
}

class _FakeDataSource implements LeaderboardDataSource {
  String? uid = 'me';
  final Map<String, List<LeaderboardEntry>> entries = {};
  List<String> friendUidsValue = const [];
  LeaderboardIdentity? identity = const LeaderboardIdentity(
    uid: 'me',
    username: 'moeen',
    avatarId: 'owl',
  );
  final List<List<String>> onlyUidRequests = [];
  final List<List<LeaderboardEntryWrite>> writeCalls = [];
  int identityReads = 0;

  @override
  String? currentUid() => uid;

  @override
  Future<List<LeaderboardEntry>> fetchTop({
    required String periodId,
    required RankBy rankBy,
    LeaderboardCursor? cursor,
    required int limit,
    List<String>? onlyUids,
  }) async {
    final all = entries[periodId] ?? const <LeaderboardEntry>[];
    if (onlyUids != null) {
      onlyUidRequests.add(List.unmodifiable(onlyUids));
      final allowed = onlyUids.toSet();
      return all.where((entry) => allowed.contains(entry.uid)).toList();
    }

    final ordered = [...all]
      ..sort((a, b) {
        final byValue = b.valueFor(rankBy).compareTo(a.valueFor(rankBy));
        return byValue != 0 ? byValue : a.uid.compareTo(b.uid);
      });
    final afterCursor = cursor == null
        ? ordered
        : ordered.where((entry) {
            final value = entry.valueFor(rankBy);
            return value < cursor.value ||
                (value == cursor.value && entry.uid.compareTo(cursor.uid) > 0);
          }).toList();
    return afterCursor.take(limit).toList();
  }

  @override
  Future<int> countGreater({
    required String periodId,
    required RankBy rankBy,
    required int value,
  }) async {
    return (entries[periodId] ?? const <LeaderboardEntry>[])
        .where((entry) => entry.valueFor(rankBy) > value)
        .length;
  }

  @override
  Future<LeaderboardEntry?> fetchEntry({
    required String periodId,
    required String uid,
  }) async {
    for (final entry in entries[periodId] ?? const <LeaderboardEntry>[]) {
      if (entry.uid == uid) return entry;
    }
    return null;
  }

  @override
  Future<List<String>> friendUids(String uid) async => friendUidsValue;

  @override
  Future<LeaderboardIdentity?> fetchIdentity(String uid) async {
    identityReads += 1;
    return identity;
  }

  @override
  Future<void> writeEntries(List<LeaderboardEntryWrite> writes) async {
    writeCalls.add(List.unmodifiable(writes));
  }
}
