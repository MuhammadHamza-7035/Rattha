import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';

/// Public profile fields the friends feature needs.
class FriendUserRecord {
  const FriendUserRecord({
    required this.uid,
    required this.username,
    required this.avatarId,
    required this.level,
    required this.currentStreak,
    this.totalXp = 0,
    this.bestStreak = 0,
    this.cardsReviewed = 0,
    this.joinedAt,
    this.showcaseBadges = const [],
    this.friendCode = '',
  });

  final String uid;
  final String username;
  final String avatarId;
  final int level;
  final int currentStreak;
  final int totalXp;
  final int bestStreak;
  final int cardsReviewed;
  final DateTime? joinedAt;
  final List<String> showcaseBadges;
  final String friendCode;
}

/// One request document (`users/{uid}/friend_requests/{fromUid}`).
class FriendRequestRecord {
  const FriendRequestRecord({required this.fromUid, required this.requestedAt});

  final String fromUid;
  final DateTime requestedAt;
}

/// One block document from either side.
class BlockRecord {
  const BlockRecord({required this.uid, required this.blockedAt});

  final String uid;
  final DateTime blockedAt;
}

/// Low-level Firestore access for the social graph.
///
/// The repository owns the business rules (state machine, both-way writes,
/// validation); this interface keeps them testable with a fake.
abstract interface class FriendsDataSource {
  String? currentUid();

  Stream<List<String>> watchFriendUids(String uid);

  Stream<List<FriendRequestRecord>> watchIncomingRequests(String uid);

  Stream<List<BlockRecord>> watchBlocks(String uid);

  Stream<List<BlockRecord>> watchBlockedBy(String uid);

  Future<List<BlockRecord>> blockRecords(String uid);

  Future<List<BlockRecord>> blockedByRecords(String uid);

  Future<FriendUserRecord?> fetchUser(String uid);

  Future<String?> resolveFriendCode(String code);

  Future<void> ensureFriendCode({required String uid, required String code});

  /// First-time fallback for profiles created before friend codes shipped.
  Future<void> claimFriendCode({required String uid, required String code});

  Future<bool> hasFriend({required String uid, required String otherUid});

  Future<bool> hasIncomingRequest({
    required String uid,
    required String fromUid,
  });

  /// True when either side blocked the other.
  Future<bool> hasBlock({required String uid, required String otherUid});

  Future<void> addRequest({
    required String uid,
    required String fromUid,
    required DateTime at,
  });

  Future<void> deleteRequest({required String uid, required String fromUid});

  Future<void> addFriend({
    required String uid,
    required String friendUid,
    required DateTime at,
  });

  Future<void> deleteFriend({required String uid, required String friendUid});

  Future<void> addBlock({
    required String uid,
    required String blockedUid,
    required DateTime at,
  });

  Future<void> deleteBlock({required String uid, required String blockedUid});

  Future<void> submitReport({
    required String reporterUid,
    required String reportedUid,
    required String reason,
    required String note,
    required DateTime at,
  });
}

/// Firestore implementation of [FriendsDataSource].
class FirestoreFriendsDataSource implements FriendsDataSource {
  FirestoreFriendsDataSource({this.firestore, this.auth});

  static const usersCollection = 'users';
  static const friendsCollection = 'friends';
  static const requestsCollection = 'friend_requests';
  static const blocksCollection = 'blocks';
  static const blockedByCollection = 'blocked_by';
  static const friendCodesCollection = 'friend_codes';
  static const reportsCollection = 'reports';

  final FirebaseFirestore? firestore;
  final FirebaseAuth? auth;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  FirebaseAuth get _authInstance => auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _userSub(
    String uid,
    String collection,
  ) {
    return _db.collection(usersCollection).doc(uid).collection(collection);
  }

  @override
  String? currentUid() {
    try {
      return _authInstance.currentUser?.uid;
    } catch (_) {
      // Firebase was not initialised (tests / guest-only build).
      return null;
    }
  }

  @override
  Stream<List<String>> watchFriendUids(String uid) {
    return _userSub(uid, friendsCollection).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.id).toList(growable: false),
    );
  }

  @override
  Stream<List<FriendRequestRecord>> watchIncomingRequests(String uid) {
    return _userSub(uid, requestsCollection).snapshots().map((snapshot) {
      final records = <FriendRequestRecord>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        records.add(
          FriendRequestRecord(
            fromUid: (data['fromUid'] as String?) ?? doc.id,
            requestedAt: _date(data['createdAt']) ?? DateTime.now(),
          ),
        );
      }
      records.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
      return records;
    });
  }

  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) {
    return _userSub(uid, blocksCollection).snapshots().map(
      (snapshot) => _blockRecords(snapshot, uidField: 'blockedUid'),
    );
  }

  @override
  Stream<List<BlockRecord>> watchBlockedBy(String uid) {
    return _userSub(uid, blockedByCollection).snapshots().map(
      (snapshot) => _blockRecords(snapshot, uidField: 'blockedUid'),
    );
  }

  List<BlockRecord> _blockRecords(
    QuerySnapshot<Map<String, dynamic>> snapshot, {
    required String uidField,
  }) {
    final records = <BlockRecord>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      records.add(
        BlockRecord(
          uid: (data[uidField] as String?) ?? doc.id,
          blockedAt: _date(data['blockedAt']) ?? DateTime.now(),
        ),
      );
    }
    records.sort((a, b) => b.blockedAt.compareTo(a.blockedAt));
    return records;
  }

  @override
  Future<List<BlockRecord>> blockRecords(String uid) {
    return _guard(() async {
      final snapshot = await _userSub(uid, blocksCollection).get();
      return _blockRecords(snapshot, uidField: 'blockedUid');
    });
  }

  @override
  Future<List<BlockRecord>> blockedByRecords(String uid) {
    return _guard(() async {
      final snapshot = await _userSub(uid, blockedByCollection).get();
      return _blockRecords(snapshot, uidField: 'blockedUid');
    });
  }

  @override
  Future<FriendUserRecord?> fetchUser(String uid) {
    return _guard(() async {
      final snapshot = await _db.collection(usersCollection).doc(uid).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      final username = (data['username'] as String?) ?? '';
      if (username.isEmpty) return null;
      return FriendUserRecord(
        uid: uid,
        username: username,
        avatarId: (data['avatarId'] as String?) ?? 'owl',
        level: _int(data['level']) ?? 1,
        currentStreak: _int(data['currentStreak']) ?? 0,
        totalXp: _int(data['totalXp']) ?? 0,
        bestStreak: _int(data['bestStreak']) ?? 0,
        cardsReviewed: _int(data['cardsReviewed']) ?? 0,
        joinedAt: _date(data['joinedAt']),
        showcaseBadges: _strings(data['showcaseBadges']),
        friendCode: (data['friendCode'] as String?) ?? '',
      );
    });
  }

  @override
  Future<String?> resolveFriendCode(String code) {
    return _guard(() async {
      final snapshot = await _db
          .collection(friendCodesCollection)
          .doc(code)
          .get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      final uid = data['uid'];
      return uid is String && uid.isNotEmpty ? uid : null;
    });
  }

  @override
  Future<void> ensureFriendCode({required String uid, required String code}) {
    return _guard(() async {
      final reference = _db.collection(friendCodesCollection).doc(code);
      final snapshot = await reference.get();
      if (snapshot.exists) return;
      try {
        await reference.set({'uid': uid});
      } on FirebaseException catch (error) {
        // A parallel claim won the race; that is fine.
        if (error.code != 'already-exists') rethrow;
      }
    });
  }

  @override
  Future<void> claimFriendCode({required String uid, required String code}) {
    return _guard(() async {
      final userRef = _db.collection(usersCollection).doc(uid);
      final codeRef = _db.collection(friendCodesCollection).doc(code);
      await _db.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userRef);
        final codeSnapshot = await transaction.get(codeRef);
        if (!userSnapshot.exists) return;
        if (codeSnapshot.exists &&
            codeSnapshot.data()?['uid'] != userSnapshot.data()?['uid']) {
          return;
        }
        transaction.set(codeRef, {'uid': uid});
        transaction.update(userRef, {'friendCode': code});
      });
    });
  }

  @override
  Future<bool> hasFriend({required String uid, required String otherUid}) {
    return _guard(() async {
      final snapshot = await _userSub(
        uid,
        friendsCollection,
      ).doc(otherUid).get();
      return snapshot.exists;
    });
  }

  @override
  Future<bool> hasIncomingRequest({
    required String uid,
    required String fromUid,
  }) {
    return _guard(() async {
      final snapshot = await _userSub(
        uid,
        requestsCollection,
      ).doc(fromUid).get();
      return snapshot.exists;
    });
  }

  @override
  Future<bool> hasBlock({required String uid, required String otherUid}) {
    return _guard(() async {
      final mine = await _userSub(uid, blocksCollection).doc(otherUid).get();
      if (mine.exists) return true;
      final theirs = await _userSub(
        uid,
        blockedByCollection,
      ).doc(otherUid).get();
      return theirs.exists;
    });
  }

  @override
  Future<void> addRequest({
    required String uid,
    required String fromUid,
    required DateTime at,
  }) {
    return _guard(() async {
      await _userSub(uid, requestsCollection).doc(fromUid).set({
        'fromUid': fromUid,
        'createdAt': Timestamp.fromDate(at),
      });
    });
  }

  @override
  Future<void> deleteRequest({required String uid, required String fromUid}) {
    return _guard(() async {
      await _userSub(uid, requestsCollection).doc(fromUid).delete();
    });
  }

  @override
  Future<void> addFriend({
    required String uid,
    required String friendUid,
    required DateTime at,
  }) {
    return _guard(() async {
      await _userSub(uid, friendsCollection).doc(friendUid).set({
        'uid': friendUid,
        'friendsSince': Timestamp.fromDate(at),
      });
    });
  }

  @override
  Future<void> deleteFriend({required String uid, required String friendUid}) {
    return _guard(() async {
      await _userSub(uid, friendsCollection).doc(friendUid).delete();
    });
  }

  @override
  Future<void> addBlock({
    required String uid,
    required String blockedUid,
    required DateTime at,
  }) {
    return _guard(() async {
      final timestamp = Timestamp.fromDate(at);
      final batch = _db.batch();
      batch.set(_userSub(uid, blocksCollection).doc(blockedUid), {
        'blockedUid': blockedUid,
        'blockedAt': timestamp,
      });
      batch.set(_userSub(blockedUid, blockedByCollection).doc(uid), {
        'blockedUid': blockedUid,
        'blockedAt': timestamp,
      });
      await batch.commit();
    });
  }

  @override
  Future<void> deleteBlock({required String uid, required String blockedUid}) {
    return _guard(() async {
      final batch = _db.batch();
      batch.delete(_userSub(uid, blocksCollection).doc(blockedUid));
      batch.delete(_userSub(blockedUid, blockedByCollection).doc(uid));
      await batch.commit();
    });
  }

  @override
  Future<void> submitReport({
    required String reporterUid,
    required String reportedUid,
    required String reason,
    required String note,
    required DateTime at,
  }) {
    return _guard(() async {
      await _db.collection(reportsCollection).add({
        'reporterUid': reporterUid,
        'reportedUid': reportedUid,
        'reason': reason,
        'note': note,
        'createdAt': Timestamp.fromDate(at),
      });
    });
  }

  int? _int(Object? value) => value is num ? value.toInt() : null;

  DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  List<String> _strings(Object? value) {
    if (value is Iterable) return List.unmodifiable(value.whereType<String>());
    return const [];
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FriendsException {
      rethrow;
    } on FirebaseException catch (error) {
      final offline = switch (error.code) {
        'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' ||
        'not-found' => true,
        _ => false,
      };
      throw FriendsException(
        offline ? FriendsFailure.offline : FriendsFailure.unknown,
        error.message,
      );
    } catch (error) {
      throw FriendsException(FriendsFailure.unknown, error.toString());
    }
  }
}
