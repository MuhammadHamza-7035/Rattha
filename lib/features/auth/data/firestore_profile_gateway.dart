import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rattha/features/auth/data/auth_gateway.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

/// Firestore implementation of [ProfileGateway] over `users` and `usernames`.
class FirestoreProfileGateway implements ProfileGateway {
  FirestoreProfileGateway({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const usersCollection = 'users';
  static const usernamesCollection = 'usernames';
  static const friendCodesCollection = 'friend_codes';

  final FirebaseFirestore _firestore;

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _firestore
        .collection(usersCollection)
        .doc(uid)
        .snapshots()
        .map((snapshot) => snapshot.exists ? _fromMap(snapshot.data()!) : null);
  }

  @override
  Future<UserProfile?> fetchProfile(String uid) async {
    final snapshot = await _firestore
        .collection(usersCollection)
        .doc(uid)
        .get();
    final data = snapshot.data();
    return snapshot.exists && data != null ? _fromMap(data) : null;
  }

  @override
  Future<bool> isUsernameAvailable(String usernameLower) async {
    final snapshot = await _firestore
        .collection(usernamesCollection)
        .doc(usernameLower)
        .get();
    return !snapshot.exists;
  }

  @override
  Future<void> createProfile(UserProfile profile) async {
    final userRef = _firestore.collection(usersCollection).doc(profile.uid);
    final usernameRef = _firestore
        .collection(usernamesCollection)
        .doc(profile.usernameLower);

    await _firestore.runTransaction((transaction) async {
      final usernameSnapshot = await transaction.get(usernameRef);
      if (usernameSnapshot.exists) {
        final owner = usernameSnapshot.data()?['uid'];
        if (owner != profile.uid) {
          throw UsernameTakenException(profile.usernameLower);
        }
        return;
      }

      final userSnapshot = await transaction.get(userRef);
      // Never overwrite an existing profile (retry safety).
      if (userSnapshot.exists) return;

      // Claim a free friend code; regenerate on the (very unlikely) collision.
      var friendCode = profile.friendCode.isEmpty
          ? generateFriendCode()
          : profile.friendCode;
      DocumentReference<Map<String, dynamic>>? friendCodeRef;
      for (var attempt = 0; attempt < 5; attempt++) {
        final candidate = _firestore
            .collection(friendCodesCollection)
            .doc(friendCode);
        final codeSnapshot = await transaction.get(candidate);
        final owner = codeSnapshot.data()?['uid'];
        if (!codeSnapshot.exists || owner == profile.uid) {
          friendCodeRef = candidate;
          break;
        }
        friendCode = generateFriendCode();
      }

      transaction.set(
        userRef,
        _toMap(profile.copyWith(friendCode: friendCode)),
      );
      transaction.set(usernameRef, {'uid': profile.uid});
      if (friendCodeRef != null) {
        transaction.set(friendCodeRef, {'uid': profile.uid});
      }
    });
  }

  @override
  Future<void> deleteProfile({
    required String uid,
    required String usernameLower,
  }) async {
    final batch = _firestore.batch();
    if (usernameLower.isNotEmpty) {
      batch.delete(
        _firestore.collection(usernamesCollection).doc(usernameLower),
      );
    }
    batch.delete(_firestore.collection(usersCollection).doc(uid));
    await batch.commit();
  }

  Map<String, dynamic> _toMap(UserProfile profile) {
    return {
      'uid': profile.uid,
      'username': profile.username,
      'usernameLower': profile.usernameLower,
      'avatarId': profile.avatarId,
      'level': profile.level,
      'totalXp': profile.totalXp,
      'currentStreak': profile.currentStreak,
      'bestStreak': profile.bestStreak,
      'cardsReviewed': profile.cardsReviewed,
      'joinedAt': Timestamp.fromDate(profile.joinedAt),
      'usernameChangedAt': profile.usernameChangedAt == null
          ? null
          : Timestamp.fromDate(profile.usernameChangedAt!),
      'showcaseBadges': profile.showcaseBadges,
      'friendCode': profile.friendCode,
    };
  }

  UserProfile _fromMap(Map<String, dynamic> data) {
    final username = (data['username'] as String?) ?? '';
    return UserProfile(
      uid: (data['uid'] as String?) ?? '',
      username: username,
      avatarId: (data['avatarId'] as String?) ?? 'owl',
      level: _int(data['level']) ?? 1,
      totalXp: _int(data['totalXp']) ?? 0,
      currentStreak: _int(data['currentStreak']) ?? 0,
      bestStreak: _int(data['bestStreak']) ?? 0,
      cardsReviewed: _int(data['cardsReviewed']) ?? 0,
      joinedAt: _date(data['joinedAt']) ?? DateTime.now(),
      showcaseBadges: _strings(data['showcaseBadges']),
      friendCode: (data['friendCode'] as String?) ?? '',
      usernameChangedAt: _date(data['usernameChangedAt']),
    );
  }

  int? _int(Object? value) => value is num ? value.toInt() : null;

  DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  List<String> _strings(Object? value) {
    if (value is Iterable) {
      return List.unmodifiable(value.whereType<String>());
    }
    return const [];
  }
}
