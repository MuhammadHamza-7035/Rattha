import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';

/// Low-level access to `leaderboards/{periodId}/entries`.
///
/// The repository owns pagination, friend chunking and write splitting; this
/// interface keeps those rules testable with a fake implementation.
abstract interface class LeaderboardDataSource {
  /// UID of the signed-in user, or `null` for guests.
  String? currentUid();

  /// Returns entries for one period.
  ///
  /// When [onlyUids] is set (friends scope) the result is unordered and
  /// paginated by the repository. Otherwise entries are ordered by [rankBy]
  /// descending, then document id ascending, starting after [cursor].
  Future<List<LeaderboardEntry>> fetchTop({
    required String periodId,
    required RankBy rankBy,
    LeaderboardCursor? cursor,
    required int limit,
    List<String>? onlyUids,
  });

  /// Number of entries whose [rankBy] value is strictly greater than [value].
  Future<int> countGreater({
    required String periodId,
    required RankBy rankBy,
    required int value,
  });

  Future<LeaderboardEntry?> fetchEntry({
    required String periodId,
    required String uid,
  });

  /// UIDs from `users/{uid}/friends` (empty until P15).
  Future<List<String>> friendUids(String uid);

  /// Public identity from `users/{uid}`, or `null` when the profile is missing.
  Future<LeaderboardIdentity?> fetchIdentity(String uid);

  /// Writes all period documents in one Firestore batch.
  Future<void> writeEntries(List<LeaderboardEntryWrite> writes);
}

/// Firestore implementation of [LeaderboardDataSource].
///
/// Offline writes are queued by the Firestore SDK's default persistence; no
/// custom cache is involved.
class FirestoreLeaderboardDataSource implements LeaderboardDataSource {
  FirestoreLeaderboardDataSource({this.firestore, this.auth});

  static const leaderboardsCollection = 'leaderboards';
  static const entriesCollection = 'entries';
  static const usersCollection = 'users';
  static const friendsCollection = 'friends';

  final FirebaseFirestore? firestore;
  final FirebaseAuth? auth;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;
  FirebaseAuth get _authInstance => auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _entries(String periodId) {
    return _db
        .collection(leaderboardsCollection)
        .doc(periodId)
        .collection(entriesCollection);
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
  Future<List<LeaderboardEntry>> fetchTop({
    required String periodId,
    required RankBy rankBy,
    LeaderboardCursor? cursor,
    required int limit,
    List<String>? onlyUids,
  }) {
    return _guard(() async {
      if (onlyUids != null) {
        if (onlyUids.isEmpty) return const <LeaderboardEntry>[];
        // No orderBy here on purpose: the repository sorts friends pages in
        // memory, avoiding a composite index on (documentId, rank field).
        final snapshot = await _entries(periodId)
            .where(FieldPath.documentId, whereIn: onlyUids)
            .get();
        return snapshot.docs.map(_fromDocument).toList(growable: false);
      }

      Query<Map<String, dynamic>> query = _entries(periodId)
          .orderBy(rankBy.fieldName, descending: true)
          .orderBy(FieldPath.documentId);
      if (cursor != null) {
        query = query.startAfter([cursor.value, cursor.uid]);
      }
      final snapshot = await query.limit(limit).get();
      return snapshot.docs.map(_fromDocument).toList(growable: false);
    });
  }

  @override
  Future<int> countGreater({
    required String periodId,
    required RankBy rankBy,
    required int value,
  }) {
    return _guard(() async {
      final snapshot = await _entries(periodId)
          .where(rankBy.fieldName, isGreaterThan: value)
          .count()
          .get();
      return snapshot.count ?? 0;
    });
  }

  @override
  Future<LeaderboardEntry?> fetchEntry({
    required String periodId,
    required String uid,
  }) {
    return _guard(() async {
      final snapshot = await _entries(periodId).doc(uid).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return _fromMap(uid, data);
    });
  }

  @override
  Future<List<String>> friendUids(String uid) {
    return _guard(() async {
      final snapshot = await _db
          .collection(usersCollection)
          .doc(uid)
          .collection(friendsCollection)
          .get();
      return snapshot.docs.map((doc) => doc.id).toList(growable: false);
    });
  }

  @override
  Future<LeaderboardIdentity?> fetchIdentity(String uid) {
    return _guard(() async {
      final snapshot = await _db.collection(usersCollection).doc(uid).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      final username = (data['username'] as String?) ?? '';
      if (username.isEmpty) return null;
      return LeaderboardIdentity(
        uid: uid,
        username: username,
        avatarId: (data['avatarId'] as String?) ?? 'owl',
      );
    });
  }

  @override
  Future<void> writeEntries(List<LeaderboardEntryWrite> writes) {
    return _guard(() async {
      if (writes.isEmpty) return;
      final batch = _db.batch();
      for (final write in writes) {
        final reference = _entries(write.periodId).doc(write.identity.uid);
        batch.set(reference, {
          'uid': write.identity.uid,
          'username': write.identity.username,
          'avatarId': write.identity.avatarId,
          'xp': FieldValue.increment(write.delta.xp),
          'cards': FieldValue.increment(write.delta.cards),
          'timeSecs': FieldValue.increment(write.delta.timeSecs),
          'streak': write.delta.streak ?? 0,
          'updatedAt': Timestamp.fromDate(write.at),
        }, SetOptions(merge: true));
      }
      await batch.commit();
    });
  }

  LeaderboardEntry _fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    return _fromMap(document.id, document.data());
  }

  LeaderboardEntry _fromMap(String uid, Map<String, dynamic> data) {
    return LeaderboardEntry(
      uid: (data['uid'] as String?)?.isNotEmpty == true
          ? data['uid'] as String
          : uid,
      username: (data['username'] as String?) ?? '',
      avatarId: (data['avatarId'] as String?) ?? 'owl',
      xp: _int(data['xp']),
      cards: _int(data['cards']),
      streak: _int(data['streak']),
      timeSecs: _int(data['timeSecs']),
      updatedAt: _date(data['updatedAt']),
    );
  }

  int _int(Object? value) => value is num ? value.toInt() : 0;

  DateTime _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on LeaderboardException {
      rethrow;
    } on FirebaseException catch (error) {
      final offline = switch (error.code) {
        'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' => true,
        _ => false,
      };
      throw LeaderboardException(
        offline ? LeaderboardFailure.offline : LeaderboardFailure.unknown,
        error.message,
      );
    } catch (error) {
      throw LeaderboardException(LeaderboardFailure.unknown, error.toString());
    }
  }
}
