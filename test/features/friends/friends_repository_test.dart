import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';
import 'package:rattha/features/friends/data/friends_data_source.dart';
import 'package:rattha/features/friends/data/friends_repository_impl.dart';
import 'package:rattha/features/friends/domain/friend_code.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';

void main() {
  final clock = DateTime(2026, 12, 14, 12);

  group('friend codes', () {
    test('generated codes use the unambiguous alphabet', () {
      for (var i = 0; i < 200; i++) {
        final code = generateFriendCode();
        expect(code, hasLength(friendCodeLength));
        expect(isValidFriendCode(code), isTrue);
        expect(code.contains('0'), isFalse);
        expect(code.contains('O'), isFalse);
        expect(code.contains('1'), isFalse);
        expect(code.contains('I'), isFalse);
      }
    });

    test('generated codes are unique in practice', () {
      final codes = {for (var i = 0; i < 500; i++) generateFriendCode()};
      expect(codes, hasLength(500));
    });

    test('a profile with an existing code backfills its lookup doc', () async {
      final source = _FakeSource();
      source.users['me'] = const FriendUserRecord(
        uid: 'me',
        username: 'moeen',
        avatarId: 'owl',
        level: 4,
        currentStreak: 2,
        friendCode: 'ZXCVBNM2',
      );
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      final code = await repository.myFriendCode();

      expect(code, 'ZXCVBNM2');
      expect(source.codes['ZXCVBNM2'], 'me');
    });

    test('normalizes dashes, spaces and lowercase before validating', () {
      expect(normalizeFriendCode(' abcd-efgh '), 'ABCDEFGH');
      expect(formatFriendCode('ABCDEFGH'), 'ABCD-EFGH');
      expect(isValidFriendCode('ABCD-EFGH'), isTrue);
      expect(isValidFriendCode('ABCD-EFG'), isFalse);
      expect(isValidFriendCode('ABCD-EFG0'), isFalse);
    });
  });

  group('requests', () {
    test('send by code lands in the target inbox', () async {
      final source = _FakeSource();
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.sendRequestByCode('abcd-efgh');

      expect(source.requests['them'], hasLength(1));
      expect(source.requests['them']!.keys.single, 'me');
      expect(source.codes['ABCDEFGH'], 'them');
    });

    test('unknown or malformed codes are typed failures', () async {
      final source = _FakeSource();
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await expectLater(
        repository.sendRequestByCode('ZZZZ-ZZZZ'),
        throwsA(_failure(FriendsFailure.notFound)),
      );
      await expectLater(
        repository.sendRequestByCode('nope'),
        throwsA(_failure(FriendsFailure.invalidCode)),
      );
    });

    test('own code cannot be added', () async {
      final source = _FakeSource();
      source.codes['ABCDEFGH'] = 'me';
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await expectLater(
        repository.sendRequestByCode('ABCD-EFGH'),
        throwsA(_failure(FriendsFailure.yourself)),
      );
    });

    test('mutual requests auto-accept', () async {
      final source = _FakeSource()
        ..requests['me'] = {'them': clock}
        ..requests['them'] = {'me': clock};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.sendRequestToUser('them');

      expect(source.friends['me'], {'them'});
      expect(source.friends['them'], {'me'});
      expect(source.requests['me'], isEmpty);
      expect(source.requests['them'], isEmpty);
    });

    test('accept writes both sides and clears both inboxes', () async {
      final source = _FakeSource()
        ..requests['me'] = {'them': clock}
        ..requests['them'] = {'me': clock};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.acceptRequest('them');

      expect(source.friends['me'], {'them'});
      expect(source.friends['them'], {'me'});
      expect(source.requests['me'], isEmpty);
      expect(source.requests['them'], isEmpty);
    });

    test('decline removes only the incoming request', () async {
      final source = _FakeSource()
        ..requests['me'] = {'them': clock}
        ..requests['them'] = {'me': clock};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.declineRequest('them');

      expect(source.requests['me'], isEmpty);
      expect(source.friends['me'] ?? const <String>{}, isEmpty);
    });

    test('already friends and blocks are rejected', () async {
      final source = _FakeSource()
        ..friends['me'] = {'them'}
        ..friends['them'] = {'me'};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await expectLater(
        repository.sendRequestToUser('them'),
        throwsA(_failure(FriendsFailure.alreadyFriends)),
      );

      source.blocks['me'] = {'them'};
      await expectLater(
        repository.sendRequestByCode('ABCD-EFGH'),
        throwsA(_failure(FriendsFailure.blocked)),
      );
      await expectLater(
        repository.sendRequestToUser('them'),
        throwsA(_failure(FriendsFailure.blocked)),
      );
    });
  });

  group('blocks', () {
    test('block hides both ways and removes friendship + requests', () async {
      final source = _FakeSource()
        ..friends['me'] = {'them'}
        ..friends['them'] = {'me'}
        ..requests['me'] = {'them': clock}
        ..requests['them'] = {'me': clock};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.blockUser('them');

      expect(source.blocks['me'], {'them'});
      expect(source.blockedBy['them'], {'me'});
      expect(source.friends['me'], isEmpty);
      expect(source.friends['them'], isEmpty);
      expect(source.requests['me'], isEmpty);
      expect(source.requests['them'], isEmpty);

      final hidden = await repository.hiddenUidSet();
      expect(hidden, {'them'});
    });

    test('unblock removes both block documents', () async {
      final source = _FakeSource()
        ..blocks['me'] = {'them'}
        ..blockedBy['them'] = {'me'};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.unblockUser('them');

      expect(source.blocks['me'], isEmpty);
      expect(source.blockedBy['them'], isEmpty);
    });

    test('someone who blocked me is hidden too', () async {
      final source = _FakeSource()..blockedBy['me'] = {'them'};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      expect(await repository.hiddenUidSet(), {'them'});
      expect(await repository.linkStatus('them'), FriendLinkStatus.blocked);
    });

    test('the hidden set drives leaderboard-style filtering', () async {
      final source = _FakeSource()
        ..blocks['me'] = {'them'}
        ..blockedBy['me'] = {'zara'};
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      final hidden = await repository.hiddenUidSet();
      final visible = [
        'me',
        'them',
        'zara',
        'hamza',
      ].where((uid) => !hidden.contains(uid));

      expect(visible, ['me', 'hamza']);
    });
  });

  group('reports', () {
    test('stores the reason and a trimmed note', () async {
      final source = _FakeSource();
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      await repository.reportUser(
        uid: 'them',
        reason: ReportReason.harassment,
        note: '  rude messages  ',
      );

      final report = source.reports.single;
      expect(report.reporter, 'me');
      expect(report.reported, 'them');
      expect(report.reason, 'harassment');
      expect(report.note, 'rude messages');
    });

    test('notes longer than 200 characters are rejected', () async {
      final source = _FakeSource();
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      expect(validateReportNote('x' * 200), isNull);
      expect(validateReportNote('x' * 201), ReportNoteError.tooLong);
      await expectLater(
        repository.reportUser(
          uid: 'them',
          reason: ReportReason.other,
          note: 'x' * 201,
        ),
        throwsA(_failure(FriendsFailure.invalidNote)),
      );
      expect(source.reports, isEmpty);
    });
  });

  group('friend code backfill', () {
    test('claiming a code writes it once', () async {
      final source = _FakeSource();
      final repository = FriendsRepositoryImpl(source, clock: () => clock);

      final code = await repository.myFriendCode();

      expect(isValidFriendCode(code), isTrue);
      expect(source.codes[code], 'me');
      expect(source.users['me']!.friendCode, code);
    });
  });
}

Matcher _failure(FriendsFailure failure) => isA<FriendsException>().having(
  (error) => error.failure,
  'failure',
  failure,
);

class _FakeReport {
  const _FakeReport(this.reporter, this.reported, this.reason, this.note);

  final String reporter;
  final String reported;
  final String reason;
  final String note;
}

class _FakeSource implements FriendsDataSource {
  _FakeSource() {
    users['me'] = const FriendUserRecord(
      uid: 'me',
      username: 'moeen',
      avatarId: 'owl',
      level: 4,
      currentStreak: 2,
    );
    users['them'] = const FriendUserRecord(
      uid: 'them',
      username: 'bilal',
      avatarId: 'fox',
      level: 9,
      currentStreak: 12,
    );
    codes['ABCDEFGH'] = 'them';
  }

  String? uid = 'me';
  final users = <String, FriendUserRecord>{};
  final codes = <String, String>{};
  final friends = <String, Set<String>>{};
  final requests = <String, Map<String, DateTime>>{};
  final blocks = <String, Set<String>>{};
  final blockedBy = <String, Set<String>>{};
  final reports = <_FakeReport>[];

  @override
  String? currentUid() => uid;

  @override
  Future<FriendUserRecord?> fetchUser(String uid) async => users[uid];

  @override
  Future<String?> resolveFriendCode(String code) async => codes[code];

  @override
  Future<void> ensureFriendCode({
    required String uid,
    required String code,
  }) async {
    codes.putIfAbsent(code, () => uid);
  }

  @override
  Future<void> claimFriendCode({
    required String uid,
    required String code,
  }) async {
    codes[code] = uid;
    final user = users[uid];
    if (user != null) {
      users[uid] = FriendUserRecord(
        uid: user.uid,
        username: user.username,
        avatarId: user.avatarId,
        level: user.level,
        currentStreak: user.currentStreak,
        friendCode: code,
      );
    }
  }

  @override
  Future<bool> hasFriend({
    required String uid,
    required String otherUid,
  }) async => friends[uid]?.contains(otherUid) ?? false;

  @override
  Future<bool> hasIncomingRequest({
    required String uid,
    required String fromUid,
  }) async => requests[uid]?.containsKey(fromUid) ?? false;

  @override
  Future<bool> hasBlock({
    required String uid,
    required String otherUid,
  }) async =>
      (blocks[uid]?.contains(otherUid) ?? false) ||
      (blockedBy[uid]?.contains(otherUid) ?? false);

  @override
  Future<void> addRequest({
    required String uid,
    required String fromUid,
    required DateTime at,
  }) async {
    requests.putIfAbsent(uid, () => {})[fromUid] = at;
  }

  @override
  Future<void> deleteRequest({
    required String uid,
    required String fromUid,
  }) async {
    requests[uid]?.remove(fromUid);
  }

  @override
  Future<void> addFriend({
    required String uid,
    required String friendUid,
    required DateTime at,
  }) async {
    friends.putIfAbsent(uid, () => {}).add(friendUid);
  }

  @override
  Future<void> deleteFriend({
    required String uid,
    required String friendUid,
  }) async {
    friends[uid]?.remove(friendUid);
  }

  @override
  Future<void> addBlock({
    required String uid,
    required String blockedUid,
    required DateTime at,
  }) async {
    blocks.putIfAbsent(uid, () => {}).add(blockedUid);
    blockedBy.putIfAbsent(blockedUid, () => {}).add(uid);
  }

  @override
  Future<void> deleteBlock({
    required String uid,
    required String blockedUid,
  }) async {
    blocks[uid]?.remove(blockedUid);
    blockedBy[blockedUid]?.remove(uid);
  }

  @override
  Future<void> submitReport({
    required String reporterUid,
    required String reportedUid,
    required String reason,
    required String note,
    required DateTime at,
  }) async {
    reports.add(_FakeReport(reporterUid, reportedUid, reason, note));
  }

  @override
  Stream<List<String>> watchFriendUids(String uid) =>
      Stream.value((friends[uid] ?? const <String>{}).toList());

  @override
  Stream<List<FriendRequestRecord>> watchIncomingRequests(String uid) =>
      Stream.value([
        for (final entry in (requests[uid] ?? const {}).entries)
          FriendRequestRecord(fromUid: entry.key, requestedAt: entry.value),
      ]);

  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) =>
      Stream.value(_records(blocks[uid]));

  @override
  Stream<List<BlockRecord>> watchBlockedBy(String uid) =>
      Stream.value(_records(blockedBy[uid]));

  @override
  Future<List<BlockRecord>> blockRecords(String uid) async =>
      _records(blocks[uid]);

  @override
  Future<List<BlockRecord>> blockedByRecords(String uid) async =>
      _records(blockedBy[uid]);

  List<BlockRecord> _records(Set<String>? ids) {
    return [
      for (final id in ids ?? const <String>{})
        BlockRecord(uid: id, blockedAt: DateTime(2026, 12, 14)),
    ];
  }
}
