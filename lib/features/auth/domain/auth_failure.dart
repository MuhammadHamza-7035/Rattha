/// Machine-readable reasons an auth call can fail.
///
/// The UI maps these codes to localized copy; no message text lives here.
enum AuthFailureCode {
  invalidEmail,
  weakPassword,
  emailAlreadyInUse,
  wrongCredentials,
  userDisabled,
  tooManyRequests,
  network,
  requiresRecentLogin,
  usernameTaken,
  permissionDenied,
  invalidUsername,
  profanity,
  cancelled,
  unavailable,
  unknown,
}

/// Typed failure thrown by [AuthRepository] implementations.
class AuthFailure implements Exception {
  const AuthFailure(this.code, {this.detail});

  final AuthFailureCode code;

  /// Optional developer detail. Never shown to the user directly.
  final String? detail;

  @override
  String toString() =>
      'AuthFailure(${code.name}${detail == null ? '' : ': $detail'})';
}
