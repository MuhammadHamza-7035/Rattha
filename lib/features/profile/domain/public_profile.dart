/// Username changes are allowed once every 30 days (`usernameChangedAt`).
const usernameChangeCooldown = Duration(days: 30);

/// Whether the signed-in user may rename right now.
class UsernameChangeWindow {
  const UsernameChangeWindow({required this.canChange, this.daysRemaining = 0});

  final bool canChange;

  /// Whole days until the next change; `0` when [canChange] is true.
  final int daysRemaining;
}

/// Pure 30-day rule shared by the Edit Profile screen and its tests.
UsernameChangeWindow usernameChangeWindow({
  DateTime? lastChangedAt,
  required DateTime now,
}) {
  if (lastChangedAt == null) {
    return const UsernameChangeWindow(canChange: true);
  }
  final eligibleAt = lastChangedAt.add(usernameChangeCooldown);
  if (!now.isBefore(eligibleAt)) {
    return const UsernameChangeWindow(canChange: true);
  }
  final remaining = eligibleAt.difference(now);
  final days = (remaining.inSeconds / Duration.secondsPerDay).ceil();
  return UsernameChangeWindow(canChange: false, daysRemaining: days);
}

/// Typed failures for public profile writes.
enum PublicProfileFailure {
  unauthenticated,
  offline,
  usernameTaken,
  cooldown,
  invalidUsername,
  unknown,
}

class PublicProfileException implements Exception {
  const PublicProfileException(
    this.failure, {
    this.message,
    this.daysRemaining = 0,
  });

  final PublicProfileFailure failure;
  final String? message;
  final int daysRemaining;

  @override
  String toString() =>
      'PublicProfileException(${failure.name}'
      '${message == null ? '' : ': $message'})';
}

/// Writes for screen 24 (username + avatar).
///
/// The profile read stream stays in the auth feature; this contract only
/// covers the atomic rename transaction and avatar update.
abstract interface class PublicProfileRepository {
  /// True when no other account owns [usernameLower].
  Future<bool> isUsernameAvailable(
    String usernameLower, {
    required String currentUid,
  });

  /// Claims [newUsername] (when it changed), releases the old claim and saves
  /// [avatarId] in one transaction.
  ///
  /// Enforces the 30-day rule from the freshly read `usernameChangedAt`, so a
  /// stale screen cannot bypass it.
  Future<void> saveProfile({
    required String uid,
    required String newUsername,
    required String avatarId,
  });
}
