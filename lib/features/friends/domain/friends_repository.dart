import 'package:rattha/features/friends/domain/friend_models.dart';

/// Read/write contract for friends, requests, reports and blocks.
///
/// Implementations translate Firestore errors into [FriendsException]; the UI
/// only ever sees typed failures.
abstract interface class FriendsRepository {
  /// Friends of the signed-in user, sorted by username.
  Stream<List<FriendSummary>> watchFriends();

  /// Incoming requests waiting for Accept / Decline.
  Stream<List<FriendRequestSummary>> watchIncomingRequests();

  /// Users the signed-in user blocked, newest first.
  Stream<List<BlockedUserSummary>> watchBlockedUsers();

  /// UIDs hidden from leaderboards, friend search and profile views in both
  /// directions (my blocks plus everyone who blocked me).
  Future<Set<String>> hiddenUidSet();

  /// The signed-in user's shareable 8-character code.
  Future<String> myFriendCode();

  /// Public profile for [uid], or `null` when the document is missing.
  Future<PublicUserProfile?> fetchPublicProfile(String uid);

  /// Relationship of the signed-in user with [uid].
  Future<FriendLinkStatus> linkStatus(String uid);

  /// Resolves [code] and writes a pending request into the recipient inbox.
  Future<void> sendRequestByCode(String code);

  /// Writes a pending request for a known [uid] (other profile screen).
  Future<void> sendRequestToUser(String uid);

  Future<void> acceptRequest(String uid);

  Future<void> declineRequest(String uid);

  /// Removes the friendship on both sides.
  Future<void> removeFriend(String uid);

  /// Writes `reports/{id}` (create-only).
  Future<void> reportUser({
    required String uid,
    required ReportReason reason,
    String note = '',
  });

  /// Blocks [uid] both ways, removes the friendship and pending requests.
  Future<void> blockUser(String uid);

  /// Reverses both block documents.
  Future<void> unblockUser(String uid);
}
