import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rattha/features/profile/domain/public_profile.dart';

/// Firestore writes for Edit Profile (screen 24).
///
/// Reads stay in the auth feature (`currentProfileProvider`); this repository
/// owns the atomic rename + avatar write so the auth contract stays unchanged.
class FirestorePublicProfileRepository implements PublicProfileRepository {
  FirestorePublicProfileRepository({this.firestore});

  static const usersCollection = 'users';
  static const usernamesCollection = 'usernames';

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  @override
  Future<bool> isUsernameAvailable(
    String usernameLower, {
    required String currentUid,
  }) {
    return _guard(() async {
      final snapshot = await _firestore
          .collection(usernamesCollection)
          .doc(usernameLower)
          .get();
      if (!snapshot.exists) return true;
      return snapshot.data()?['uid'] == currentUid;
    });
  }

  @override
  Future<void> saveProfile({
    required String uid,
    required String newUsername,
    required String avatarId,
  }) {
    return _guard(() async {
      final normalized = newUsername.trim().toLowerCase();
      final userRef = _firestore.collection(usersCollection).doc(uid);

      await _firestore.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userRef);
        final data = userSnapshot.data();
        if (!userSnapshot.exists || data == null) {
          throw const PublicProfileException(PublicProfileFailure.unknown);
        }

        final currentUsername = (data['username'] as String?) ?? '';
        final currentLower =
            (data['usernameLower'] as String?) ?? currentUsername;
        if (normalized == currentUsername) {
          transaction.update(userRef, {'avatarId': avatarId});
          return;
        }

        if (!_usernamePattern.hasMatch(normalized)) {
          throw const PublicProfileException(
            PublicProfileFailure.invalidUsername,
          );
        }

        final window = usernameChangeWindow(
          lastChangedAt: _date(data['usernameChangedAt']),
          now: DateTime.now(),
        );
        if (!window.canChange) {
          throw PublicProfileException(
            PublicProfileFailure.cooldown,
            daysRemaining: window.daysRemaining,
          );
        }

        final newClaimRef = _firestore
            .collection(usernamesCollection)
            .doc(normalized);
        final claimSnapshot = await transaction.get(newClaimRef);
        if (claimSnapshot.exists && claimSnapshot.data()?['uid'] != uid) {
          throw const PublicProfileException(
            PublicProfileFailure.usernameTaken,
          );
        }

        if (currentLower.isNotEmpty && currentLower != normalized) {
          transaction.delete(
            _firestore.collection(usernamesCollection).doc(currentLower),
          );
        }
        transaction.set(newClaimRef, {'uid': uid});
        transaction.update(userRef, {
          'username': normalized,
          'usernameLower': normalized,
          'avatarId': avatarId,
          'usernameChangedAt': Timestamp.fromDate(DateTime.now()),
        });
      });
    });
  }

  static final _usernamePattern = RegExp(r'^[a-z0-9_]{3,16}$');

  DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PublicProfileException {
      rethrow;
    } on FirebaseException catch (error) {
      final offline = switch (error.code) {
        'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' => true,
        _ => false,
      };
      throw PublicProfileException(
        offline ? PublicProfileFailure.offline : PublicProfileFailure.unknown,
        message: error.message,
      );
    } catch (error) {
      throw PublicProfileException(
        PublicProfileFailure.unknown,
        message: error.toString(),
      );
    }
  }
}
