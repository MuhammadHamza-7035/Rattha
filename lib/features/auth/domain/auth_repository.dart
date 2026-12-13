import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

/// Contract for Firebase Auth + the public profile document.
///
/// Every method either succeeds or throws [AuthFailure]; raw Firebase
/// exceptions never reach the UI.
abstract interface class AuthRepository {
  /// Emits `null` while signed out and after sign-out.
  Stream<AuthAccount?> authStateChanges();

  /// Synchronous snapshot of the current session, if any.
  AuthAccount? get currentAccount;

  /// Live profile for [uid]; emits `null` until the document exists.
  Stream<UserProfile?> watchProfile(String uid);

  /// One-shot read used to decide between Create Profile and Home.
  Future<UserProfile?> fetchProfile(String uid);

  /// True when no `usernames/{usernameLower}` document exists yet.
  Future<bool> isUsernameAvailable(String username);

  Future<void> signInGoogle();

  Future<void> signInEmail({required String email, required String password});

  Future<void> signUpEmail({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// Confirms the current user again. Password accounts pass [password];
  /// Google accounts re-run the Google sheet.
  Future<void> reauthenticate({String? password});

  /// Deletes the Firestore profile, the username claim and the auth user.
  /// Local decks and review history stay on the device.
  Future<void> deleteAccount();

  /// Claims [profile.username] and writes `users/{uid}` atomically.
  Future<void> createProfile(UserProfile profile);
}
