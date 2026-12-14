import 'package:rattha/features/auth/domain/user_profile.dart';
import 'package:rattha/features/friends/data/friends_data_source.dart';
import 'package:rattha/features/friends/domain/friend_code.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/features/friends/domain/friends_repository.dart';

/// Applies the social rules on top of a [FriendsDataSource].
///
/// Everything that needs more than one document (accept, block, remove) is
/// sequenced here so the screens stay free of business logic.
class FriendsRepositoryImpl implements FriendsRepository {
  FriendsRepositoryImpl(this._source, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FriendsDataSource _source;
  final DateTime Function() _clock;

  @override
  Stream<List<FriendSummary>> watchFriends() {
    final uid = _source.currentUid();
    if (uid == null) return Stream.value(const []);
    return _source.watchFriendUids(uid).asyncMap((uids) async {
      final users = await Future.wait(
        uids.map((friendUid) => _source.fetchUser(friendUid)),
      );
      final friends = <FriendSummary>[];
      for (final user in users) {
        if (user == null) continue;
        friends.add(
          FriendSummary(
            uid: user.uid,
            username: user.username,
            avatarId: user.avatarId,
            level: user.level,
            currentStreak: user.currentStreak,
          ),
        );
      }
      friends.sort((a, b) => a.username.compareTo(b.username));
      return friends;
    });
  }

  @override
  Stream<List<FriendRequestSummary>> watchIncomingRequests() {
    final uid = _source.currentUid();
    if (uid == null) return Stream.value(const []);
    return _source.watchIncomingRequests(uid).asyncMap((requests) async {
      final users = await Future.wait(
        requests.map((request) => _source.fetchUser(request.fromUid)),
      );
      final summaries = <FriendRequestSummary>[];
      for (var index = 0; index < requests.length; index++) {
        final user = users[index];
        if (user == null) continue;
        summaries.add(
          FriendRequestSummary(
            uid: user.uid,
            username: user.username,
            avatarId: user.avatarId,
            requestedAt: requests[index].requestedAt,
          ),
        );
      }
      return summaries;
    });
  }

  @override
  Stream<List<BlockedUserSummary>> watchBlockedUsers() {
    final uid = _source.currentUid();
    if (uid == null) return Stream.value(const []);
    return _source.watchBlocks(uid).asyncMap((blocks) async {
      final users = await Future.wait(
        blocks.map((block) => _source.fetchUser(block.uid)),
      );
      final summaries = <BlockedUserSummary>[];
      for (var index = 0; index < blocks.length; index++) {
        final user = users[index];
        if (user == null) continue;
        summaries.add(
          BlockedUserSummary(
            uid: user.uid,
            username: user.username,
            avatarId: user.avatarId,
            blockedAt: blocks[index].blockedAt,
          ),
        );
      }
      return summaries;
    });
  }

  @override
  Future<Set<String>> hiddenUidSet() async {
    final uid = _source.currentUid();
    if (uid == null) return const {};
    final results = await Future.wait([
      _source.blockRecords(uid),
      _source.blockedByRecords(uid),
    ]);
    return {
      for (final block in results[0]) block.uid,
      for (final block in results[1]) block.uid,
    };
  }

  @override
  Future<String> myFriendCode() async {
    final uid = _requireUid();
    final profile = await _source.fetchUser(uid);
    if (profile == null) {
      throw const FriendsException(FriendsFailure.unauthenticated);
    }
    if (isValidFriendCode(profile.friendCode)) {
      await _source.ensureFriendCode(
        uid: uid,
        code: normalizeFriendCode(profile.friendCode),
      );
      return normalizeFriendCode(profile.friendCode);
    }
    final code = generateFriendCode();
    await _source.claimFriendCode(uid: uid, code: code);
    return code;
  }

  @override
  Future<PublicUserProfile?> fetchPublicProfile(String uid) async {
    final user = await _source.fetchUser(uid);
    if (user == null) return null;
    return PublicUserProfile(
      uid: user.uid,
      username: user.username,
      avatarId: user.avatarId,
      level: user.level,
      totalXp: user.totalXp,
      currentStreak: user.currentStreak,
      bestStreak: user.bestStreak,
      cardsReviewed: user.cardsReviewed,
      joinedAt: user.joinedAt ?? _clock(),
      showcaseBadges: user.showcaseBadges,
    );
  }

  @override
  Future<FriendLinkStatus> linkStatus(String uid) async {
    final me = _requireUid();
    if (uid == me) return FriendLinkStatus.self;
    if (await _source.hasBlock(uid: me, otherUid: uid)) {
      return FriendLinkStatus.blocked;
    }
    if (await _source.hasFriend(uid: me, otherUid: uid)) {
      return FriendLinkStatus.friends;
    }
    if (await _source.hasIncomingRequest(uid: me, fromUid: uid)) {
      return FriendLinkStatus.incomingRequest;
    }
    return FriendLinkStatus.none;
  }

  @override
  Future<void> sendRequestByCode(String code) async {
    _requireUid();
    if (!isValidFriendCode(code)) {
      throw const FriendsException(FriendsFailure.invalidCode);
    }
    final target = await _source.resolveFriendCode(normalizeFriendCode(code));
    if (target == null) {
      throw const FriendsException(FriendsFailure.notFound);
    }
    await sendRequestToUser(target);
  }

  @override
  Future<void> sendRequestToUser(String uid) async {
    final me = _requireUid();
    if (uid == me) throw const FriendsException(FriendsFailure.yourself);
    if (await _source.hasBlock(uid: me, otherUid: uid)) {
      throw const FriendsException(FriendsFailure.blocked);
    }
    if (await _source.hasFriend(uid: me, otherUid: uid)) {
      throw const FriendsException(FriendsFailure.alreadyFriends);
    }
    // Mutual interest: the other side already asked first.
    if (await _source.hasIncomingRequest(uid: me, fromUid: uid)) {
      await acceptRequest(uid);
      return;
    }
    await _source.addRequest(uid: uid, fromUid: me, at: _clock());
  }

  @override
  Future<void> acceptRequest(String uid) async {
    final me = _requireUid();
    if (await _source.hasBlock(uid: me, otherUid: uid)) {
      throw const FriendsException(FriendsFailure.blocked);
    }
    if (!await _source.hasIncomingRequest(uid: me, fromUid: uid)) {
      throw const FriendsException(FriendsFailure.noRequest);
    }
    final now = _clock();
    await _source.addFriend(uid: me, friendUid: uid, at: now);
    await _source.addFriend(uid: uid, friendUid: me, at: now);
    await _source.deleteRequest(uid: me, fromUid: uid);
    // Clean up a crossing request, if any.
    await _source.deleteRequest(uid: uid, fromUid: me);
  }

  @override
  Future<void> declineRequest(String uid) async {
    final me = _requireUid();
    if (!await _source.hasIncomingRequest(uid: me, fromUid: uid)) {
      throw const FriendsException(FriendsFailure.noRequest);
    }
    await _source.deleteRequest(uid: me, fromUid: uid);
  }

  @override
  Future<void> removeFriend(String uid) async {
    final me = _requireUid();
    await _source.deleteFriend(uid: me, friendUid: uid);
    await _source.deleteFriend(uid: uid, friendUid: me);
  }

  @override
  Future<void> reportUser({
    required String uid,
    required ReportReason reason,
    String note = '',
  }) async {
    final me = _requireUid();
    if (uid == me) throw const FriendsException(FriendsFailure.yourself);
    final trimmed = note.trim();
    if (validateReportNote(trimmed) != null) {
      throw const FriendsException(FriendsFailure.invalidNote);
    }
    await _source.submitReport(
      reporterUid: me,
      reportedUid: uid,
      reason: reason.wireName,
      note: trimmed,
      at: _clock(),
    );
  }

  @override
  Future<void> blockUser(String uid) async {
    final me = _requireUid();
    if (uid == me) throw const FriendsException(FriendsFailure.yourself);
    await _source.addBlock(uid: me, blockedUid: uid, at: _clock());
    await _source.deleteFriend(uid: me, friendUid: uid);
    await _source.deleteFriend(uid: uid, friendUid: me);
    await _source.deleteRequest(uid: me, fromUid: uid);
    await _source.deleteRequest(uid: uid, fromUid: me);
  }

  @override
  Future<void> unblockUser(String uid) async {
    final me = _requireUid();
    await _source.deleteBlock(uid: me, blockedUid: uid);
  }

  String _requireUid() {
    final uid = _source.currentUid();
    if (uid == null) {
      throw const FriendsException(FriendsFailure.unauthenticated);
    }
    return uid;
  }
}
