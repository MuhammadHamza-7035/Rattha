/// Minimal identity for the signed-in Firebase user.
///
/// The public profile (username, avatar, stats) lives in [UserProfile].
class AuthAccount {
  const AuthAccount({
    required this.uid,
    this.email,
    this.isPasswordAccount = false,
  });

  final String uid;
  final String? email;

  /// True when the account signs in with email/password (needs a password to
  /// re-authenticate). Google accounts re-authenticate with Google instead.
  final bool isPasswordAccount;

  @override
  bool operator ==(Object other) =>
      other is AuthAccount &&
      other.uid == uid &&
      other.email == email &&
      other.isPasswordAccount == isPasswordAccount;

  @override
  int get hashCode => Object.hash(uid, email, isPasswordAccount);
}
