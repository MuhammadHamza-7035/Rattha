import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:rattha/features/auth/data/auth_gateway.dart';
import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';

/// FirebaseAuth + google_sign_in implementation of [AuthGateway].
class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleInitialization;

  @override
  Stream<AuthAccount?> authStateChanges() {
    return _auth.authStateChanges().map(_toAccount);
  }

  @override
  AuthAccount? get currentAccount => _toAccount(_auth.currentUser);

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    final credential = await _googleCredential();
    await _auth.signInWithCredential(credential);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    try {
      if (_googleInitialization != null) {
        await _googleSignIn.signOut();
      }
    } on GoogleSignInException catch (_) {
      // Signing out of Firebase is what matters; Google state is best effort.
    }
    await _auth.signOut();
  }

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure(AuthFailureCode.requiresRecentLogin);
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  @override
  Future<void> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthFailureCode.requiresRecentLogin);
    }
    final credential = await _googleCredential();
    await user.reauthenticateWithCredential(credential);
  }

  @override
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthFailureCode.requiresRecentLogin);
    }
    await user.delete();
  }

  AuthAccount? _toAccount(User? user) {
    if (user == null) return null;
    return AuthAccount(
      uid: user.uid,
      email: user.email,
      // Provider id for email/password accounts in Firebase Auth.
      isPasswordAccount: user.providerData.any(
        (info) => info.providerId == 'password',
      ),
    );
  }

  Future<AuthCredential> _googleCredential() async {
    try {
      await (_googleInitialization ??= _googleSignIn.initialize());
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          AuthFailureCode.unavailable,
          detail: 'Google did not return an idToken.',
        );
      }
      return GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (error) {
      throw _mapGoogleError(error);
    }
  }

  AuthFailure _mapGoogleError(GoogleSignInException error) {
    if (error.code == GoogleSignInExceptionCode.canceled) {
      return const AuthFailure(AuthFailureCode.cancelled);
    }
    if (error.code == GoogleSignInExceptionCode.clientConfigurationError ||
        error.code == GoogleSignInExceptionCode.providerConfigurationError) {
      return AuthFailure(
        AuthFailureCode.unavailable,
        detail: error.description ?? error.code.name,
      );
    }
    return AuthFailure(
      AuthFailureCode.unknown,
      detail: error.description ?? error.code.name,
    );
  }
}
