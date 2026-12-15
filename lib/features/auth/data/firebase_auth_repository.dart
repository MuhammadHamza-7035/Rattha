import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:rattha/features/auth/data/auth_gateway.dart';
import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/auth_repository.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

/// [AuthRepository] that talks to Firebase through the gateway seams.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._profiles);

  final AuthGateway _auth;
  final ProfileGateway _profiles;

  @override
  Stream<AuthAccount?> authStateChanges() => _auth.authStateChanges();

  @override
  AuthAccount? get currentAccount => _auth.currentAccount;

  @override
  Stream<UserProfile?> watchProfile(String uid) => _profiles.watchProfile(uid);

  @override
  Future<UserProfile?> fetchProfile(String uid) {
    return _guard(() => _profiles.fetchProfile(uid));
  }

  @override
  Future<bool> isUsernameAvailable(String username) {
    final normalized = normalizeUsername(username);
    if (_usernameIsMalformed(normalized)) {
      return Future.value(false);
    }
    return _guard(() => _profiles.isUsernameAvailable(normalized));
  }

  @override
  Future<void> signInGoogle() {
    return _guard(_auth.signInWithGoogle);
  }

  @override
  Future<void> signInEmail({required String email, required String password}) {
    return _guard(
      () => _auth.signInWithEmail(
        email: email.trim().toLowerCase(),
        password: password,
      ),
    );
  }

  @override
  Future<void> signUpEmail({required String email, required String password}) {
    return _guard(
      () => _auth.signUpWithEmail(
        email: email.trim().toLowerCase(),
        password: password,
      ),
    );
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _guard(
      () => _auth.sendPasswordResetEmail(email.trim().toLowerCase()),
    );
  }

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<void> reauthenticate({String? password}) {
    return _guard(() async {
      if (currentAccount?.isPasswordAccount ?? false) {
        if (password == null || password.isEmpty) {
          throw const AuthFailure(AuthFailureCode.requiresRecentLogin);
        }
        await _auth.reauthenticateWithPassword(password);
      } else {
        await _auth.reauthenticateWithGoogle();
      }
    });
  }

  @override
  Future<void> deleteAccount() {
    return _guard(() async {
      final account = currentAccount;
      if (account == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      // Remove public data first; if this fails the auth user is preserved so
      // the user can retry instead of leaving orphaned documents.
      final profile = await _profiles.fetchProfile(account.uid);
      await _profiles.deleteProfile(
        uid: account.uid,
        usernameLower: profile?.usernameLower ?? '',
      );
      await _auth.deleteCurrentUser();
    });
  }

  @override
  Future<void> createProfile(UserProfile profile) {
    return _guard(() async {
      if (_usernameIsMalformed(profile.username)) {
        throw const AuthFailure(AuthFailureCode.invalidUsername);
      }
      await _profiles.createProfile(profile);
    });
  }

  bool _usernameIsMalformed(String username) {
    return username.length < minUsernameLength ||
        username.length > maxUsernameLength ||
        !RegExp(r'^[a-z0-9_]+$').hasMatch(username);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthFailure {
      rethrow;
    } on UsernameTakenException catch (error) {
      _debugLogError(error, message: error.username);
      throw const AuthFailure(AuthFailureCode.usernameTaken);
    } on AuthGatewayException catch (error) {
      _debugLogError(error, code: error.code, message: error.detail);
      throw _mapAuthCode(error.code, detail: error.detail);
    } on FirebaseAuthException catch (error) {
      _debugLogError(error, code: error.code, message: error.message);
      throw _mapAuthError(error);
    } on FirebaseException catch (error) {
      _debugLogError(error, code: error.code, message: error.message);
      throw _mapFirestoreError(error);
    } catch (error) {
      _debugLogError(error, message: error.toString());
      throw AuthFailure(AuthFailureCode.unknown, detail: error.toString());
    }
  }

  void _debugLogError(Object error, {String? code, String? message}) {
    if (!kDebugMode) return;
    debugPrint(
      'FirebaseAuthRepository: ${error.runtimeType} '
      'code=${code ?? '-'} message=${message ?? '-'}',
    );
  }

  AuthFailure _mapAuthError(FirebaseAuthException error) {
    return _mapAuthCode(error.code, detail: error.message);
  }

  AuthFailure _mapAuthCode(String code, {String? detail}) {
    final mapped = switch (code) {
      'invalid-email' => AuthFailureCode.invalidEmail,
      'weak-password' => AuthFailureCode.weakPassword,
      'email-already-in-use' => AuthFailureCode.emailAlreadyInUse,
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'invalid-login-credentials' => AuthFailureCode.wrongCredentials,
      'user-disabled' => AuthFailureCode.userDisabled,
      'too-many-requests' => AuthFailureCode.tooManyRequests,
      'network-request-failed' => AuthFailureCode.network,
      'requires-recent-login' => AuthFailureCode.requiresRecentLogin,
      _ => AuthFailureCode.unknown,
    };
    return AuthFailure(mapped, detail: detail);
  }

  AuthFailure _mapFirestoreError(FirebaseException error) {
    final code = switch (error.code) {
      'unavailable' ||
      'deadline-exceeded' ||
      'unauthenticated' => AuthFailureCode.network,
      'permission-denied' => AuthFailureCode.permissionDenied,
      _ => AuthFailureCode.unknown,
    };
    return AuthFailure(code, detail: error.message);
  }
}
