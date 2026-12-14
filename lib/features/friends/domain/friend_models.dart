/// Where the signed-in user stands with another user.
enum FriendLinkStatus { self, friends, incomingRequest, none, blocked }

/// One row of the Friends list.
class FriendSummary {
  const FriendSummary({
    required this.uid,
    required this.username,
    required this.avatarId,
    required this.level,
    required this.currentStreak,
  });

  final String uid;
  final String username;
  final String avatarId;
  final int level;
  final int currentStreak;
}

/// One pending incoming friend request.
class FriendRequestSummary {
  const FriendRequestSummary({
    required this.uid,
    required this.username,
    required this.avatarId,
    required this.requestedAt,
  });

  final String uid;
  final String username;
  final String avatarId;
  final DateTime requestedAt;
}

/// One entry of the blocked users list (screen 31).
class BlockedUserSummary {
  const BlockedUserSummary({
    required this.uid,
    required this.username,
    required this.avatarId,
    required this.blockedAt,
  });

  final String uid;
  final String username;
  final String avatarId;
  final DateTime blockedAt;
}

/// Public fields of another user's profile (screen 28).
class PublicUserProfile {
  const PublicUserProfile({
    required this.uid,
    required this.username,
    required this.avatarId,
    required this.level,
    required this.totalXp,
    required this.currentStreak,
    required this.bestStreak,
    required this.cardsReviewed,
    required this.joinedAt,
    this.showcaseBadges = const [],
  });

  final String uid;
  final String username;
  final String avatarId;
  final int level;
  final int totalXp;
  final int currentStreak;
  final int bestStreak;
  final int cardsReviewed;
  final DateTime joinedAt;
  final List<String> showcaseBadges;
}

/// Why the user reports someone (pop-up P5).
enum ReportReason { offensiveUsername, cheating, harassment, other }

extension ReportReasonX on ReportReason {
  /// Stored in `reports/{id}.reason`.
  String get wireName => switch (this) {
    ReportReason.offensiveUsername => 'offensive_username',
    ReportReason.cheating => 'cheating',
    ReportReason.harassment => 'harassment',
    ReportReason.other => 'other',
  };
}

/// The note is optional; the spec caps it at 200 characters.
const maxReportNoteLength = 200;

enum ReportNoteError { tooLong }

/// Validates the optional report note against the 200-character cap.
ReportNoteError? validateReportNote(String note) {
  return note.trim().length > maxReportNoteLength
      ? ReportNoteError.tooLong
      : null;
}

/// Typed failures so the UI never shows raw Firestore errors.
enum FriendsFailure {
  unauthenticated,
  offline,
  invalidCode,
  notFound,
  alreadyFriends,
  yourself,
  blocked,
  requestPending,
  noRequest,
  invalidNote,
  unknown,
}

class FriendsException implements Exception {
  const FriendsException(this.failure, [this.message]);

  final FriendsFailure failure;
  final String? message;

  @override
  String toString() =>
      'FriendsException(${failure.name}${message == null ? '' : ': $message'})';
}
