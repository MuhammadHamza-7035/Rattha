import 'dart:math';

/// Public profile stored at `users/{uid}` in Firestore.
class UserProfile {
  const UserProfile({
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
    this.friendCode = '',
    this.usernameChangedAt,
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
  final String friendCode;
  final DateTime? usernameChangedAt;

  /// Lowercase form used for the `usernames/{lower}` uniqueness document.
  String get usernameLower => username.toLowerCase();

  UserProfile copyWith({
    String? username,
    String? avatarId,
    int? level,
    int? totalXp,
    int? currentStreak,
    int? bestStreak,
    int? cardsReviewed,
    DateTime? joinedAt,
    List<String>? showcaseBadges,
    String? friendCode,
    DateTime? usernameChangedAt,
  }) {
    return UserProfile(
      uid: uid,
      username: username ?? this.username,
      avatarId: avatarId ?? this.avatarId,
      level: level ?? this.level,
      totalXp: totalXp ?? this.totalXp,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      cardsReviewed: cardsReviewed ?? this.cardsReviewed,
      joinedAt: joinedAt ?? this.joinedAt,
      showcaseBadges: showcaseBadges ?? this.showcaseBadges,
      friendCode: friendCode ?? this.friendCode,
      usernameChangedAt: usernameChangedAt ?? this.usernameChangedAt,
    );
  }
}

/// Unambiguous friend code (no 0/O or 1/I) used by the Friends feature.
String generateFriendCode({Random? random}) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final source = random ?? Random.secure();
  return List.generate(
    8,
    (_) => alphabet[source.nextInt(alphabet.length)],
  ).join();
}
