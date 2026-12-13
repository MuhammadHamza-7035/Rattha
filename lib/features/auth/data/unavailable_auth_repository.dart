import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/auth_repository.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

/// Guest-only fallback used when Firebase is not configured on this build.
///
/// The app must keep working offline and as a guest; every account action
/// fails with a typed [AuthFailureCode.unavailable] instead of crashing.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  @override
  Stream<AuthAccount?> authStateChanges() => Stream.value(null);

  @override
  AuthAccount? get currentAccount => null;

  @override
  Stream<UserProfile?> watchProfile(String uid) => Stream.value(null);

  @override
  Future<UserProfile?> fetchProfile(String uid) async => null;

  @override
  Future<bool> isUsernameAvailable(String username) async => false;

  @override
  Future<void> signInGoogle() => _unavailable();

  @override
  Future<void> signInEmail({required String email, required String password}) =>
      _unavailable();

  @override
  Future<void> signUpEmail({required String email, required String password}) =>
      _unavailable();

  @override
  Future<void> sendPasswordReset(String email) => _unavailable();

  @override
  Future<void> signOut() async {}

  @override
  Future<void> reauthenticate({String? password}) => _unavailable();

  @override
  Future<void> deleteAccount() => _unavailable();

  @override
  Future<void> createProfile(UserProfile profile) => _unavailable();

  Future<void> _unavailable() {
    throw const AuthFailure(
      AuthFailureCode.unavailable,
      detail: 'Firebase is not configured.',
    );
  }
}
