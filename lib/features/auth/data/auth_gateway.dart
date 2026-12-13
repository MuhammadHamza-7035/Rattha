import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

/// Thrown when another user already owns the requested username.
class UsernameTakenException implements Exception {
  const UsernameTakenException(this.username);

  final String username;
}

/// Transport-level auth error code thrown by a gateway implementation.
///
/// Kept separate from Firebase classes so the repository can be tested with
/// plain Dart fakes.
class AuthGatewayException implements Exception {
  const AuthGatewayException(this.code, {this.detail});

  final String code;
  final String? detail;
}

/// Thin seam over Firebase Auth + Google Sign-In so the repository can be
/// unit-tested without plugins.
abstract interface class AuthGateway {
  Stream<AuthAccount?> authStateChanges();

  AuthAccount? get currentAccount;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<void> reauthenticateWithPassword(String password);

  Future<void> reauthenticateWithGoogle();

  Future<void> deleteCurrentUser();
}

/// Thin seam over the Firestore `users` / `usernames` collections.
abstract interface class ProfileGateway {
  Stream<UserProfile?> watchProfile(String uid);

  Future<UserProfile?> fetchProfile(String uid);

  Future<bool> isUsernameAvailable(String usernameLower);

  /// Atomically claims the username and writes the profile document.
  ///
  /// Throws [UsernameTakenException] when the username document is already
  /// owned by someone else.
  Future<void> createProfile(UserProfile profile);

  /// Deletes `usernames/{lower}` and `users/{uid}` in one batch.
  Future<void> deleteProfile({
    required String uid,
    required String usernameLower,
  });
}
