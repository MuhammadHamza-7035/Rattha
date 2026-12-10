/// Asks the platform for permission to post notifications.
///
/// Implementations must never throw: a denied or unavailable platform simply
/// answers `false` so onboarding can continue.
abstract interface class NotificationPermissionService {
  /// Shows the system prompt. Returns `true` only when the user allowed it.
  Future<bool> requestPermission();
}
