import 'dart:convert';

import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/gamification/domain/badges.dart';
import 'package:rattha/features/gamification/domain/xp.dart';
import 'package:rattha/features/profile/domain/profile_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads P03 local data and stores profile-only preferences without schema work.
class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._database);

  static const _firstLaunchKey = LocalStorageKeys.profileFirstLaunchDate;
  static const _showcaseKey = LocalStorageKeys.profileShowcaseBadges;

  final AppDatabase _database;

  @override
  Future<ProfileOverview> loadOverview() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final firstLaunch = prefs.getString(_firstLaunchKey);
    final inferredFirstLaunch = firstLaunch == null
        ? await _firstKnownActivityDate() ?? now
        : DateTime.tryParse(firstLaunch)?.toLocal() ?? now;
    final joinedAt = inferredFirstLaunch;
    if (firstLaunch == null) {
      await prefs.setString(_firstLaunchKey, joinedAt.toIso8601String());
    }

    final guest = prefs.getBool(LocalStorageKeys.guestMode) ?? true;
    final logs = await _database.select(_database.reviewLogs).get();
    final cards = await _database.select(_database.cards).get();
    final xpEvents = await _database.select(_database.xpEvents).get();
    final totalXp = xpEvents.fold<int>(0, (sum, event) => sum + event.amount);
    final progress = xpProgressFor(totalXp);
    final streak = await (_database.select(
      _database.streakState,
    )..where((row) => row.id.equals('default'))).getSingleOrNull();
    final earned = await _earnedByFamily();
    final storedShowcase = prefs.getStringList(_showcaseKey);
    final earnedBadges = earned.entries.toList()
      ..sort((a, b) => b.value.tier.index.compareTo(a.value.tier.index));
    final earnedIds = await _earnedBadgeIds();
    final showcaseIds = storedShowcase == null
        ? earnedBadges
              .take(3)
              .map((entry) => '${entry.key.name}:${entry.value.tier.name}')
              .toList()
        : storedShowcase.where(earnedIds.contains).take(3).toList();

    return ProfileOverview(
      displayName: null,
      avatarId: 'owl',
      isGuest: guest,
      totalXp: totalXp,
      level: progress.level,
      xpInLevel: progress.xpInLevel,
      xpForNextLevel: progress.xpForNextLevel,
      currentStreak: streak?.currentStreak ?? 0,
      bestStreak: streak?.bestStreak ?? 0,
      cardsReviewed: logs.length,
      totalCards: cards.length,
      joinedAt: joinedAt,
      showcaseBadgeIds: showcaseIds,
    );
  }

  @override
  Future<ProfileStatsSnapshot> loadStats() async {
    final logs = await _database.select(_database.reviewLogs).get();
    final cards = await _database.select(_database.cards).get();
    return ProfileStatsSnapshot(
      reviews: [
        for (final log in logs)
          ProfileReviewEntry(
            reviewedAt: log.reviewedAt,
            rating: log.rating,
            previousState: _previousState(log.prevState),
          ),
      ],
      cards: [
        for (final card in cards)
          ProfileCardEntry(state: card.state, stability: card.stability),
      ],
    );
  }

  @override
  Future<List<BadgeProgress>> loadBadges() async {
    final values = await _badgeValues();
    final earned = await _earnedByFamily();
    return List.unmodifiable([
      for (final spec in badgeFamilies)
        () {
          final value = values.valueFor(spec.family);
          final earnedBadge = earned[spec.family];
          final next = spec.tiers.where((tier) => tier.threshold > value);
          final nextTier = next.isEmpty ? null : next.first;
          final reached = spec.tiers.where((tier) => tier.threshold <= value);
          final progressFrom = reached.isEmpty ? 0 : reached.last.threshold;
          return BadgeProgress(
            familyId: spec.family.name,
            value: value,
            earnedTier: earnedBadge?.tier.name,
            earnedAt: earnedBadge?.earnedAt,
            progressFrom: progressFrom,
            nextTier: nextTier?.tier.name,
            nextThreshold: nextTier?.threshold,
          );
        }(),
    ]);
  }

  @override
  Future<void> saveShowcaseBadgeIds(List<String> badgeIds) async {
    final earnedIds = await _earnedBadgeIds();
    final validIds = badgeIds.where(earnedIds.contains).take(3).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_showcaseKey, validIds);
  }

  Future<DateTime?> _firstKnownActivityDate() async {
    final decks = await _database.select(_database.decks).get();
    final reviews = await _database.select(_database.reviewLogs).get();
    final dates = [
      ...decks.map((deck) => deck.createdAt.toLocal()),
      ...reviews.map((review) => review.reviewedAt.toLocal()),
    ];
    if (dates.isEmpty) return null;
    dates.sort();
    return dates.first;
  }

  Future<BadgeStats> _badgeValues() async {
    final logs = await _database.select(_database.reviewLogs).get();
    final days = <String>{};
    var nightOwl = 0;
    var earlyBird = 0;
    for (final log in logs) {
      final local = log.reviewedAt.toLocal();
      days.add(_dateKey(local));
      if (local.hour >= 22 || local.hour < 4) nightOwl++;
      if (local.hour >= 4 && local.hour < 6) earlyBird++;
    }
    final daily = await _database.select(_database.dailyStats).get();
    final decks = await _database.select(_database.decks).get();
    final streak = await (_database.select(
      _database.streakState,
    )..where((row) => row.id.equals('default'))).getSingleOrNull();
    final xpEvents = await _database.select(_database.xpEvents).get();
    return BadgeStats(
      streakDays: streak?.currentStreak ?? 0,
      decksCreated: decks.length,
      goalsHit: daily.where((row) => row.goalHit).length,
      nightOwlReviews: nightOwl,
      cardsReviewed: logs.length,
      totalXp: xpEvents.fold<int>(0, (sum, row) => sum + row.amount),
      daysStudied: days.length,
      earlyBirdReviews: earlyBird,
    );
  }

  Future<Set<String>> _earnedBadgeIds() async {
    final rows = await _database.select(_database.badgesEarned).get();
    final ids = <String>{};
    for (final row in rows) {
      if (BadgeFamily.values.any((family) => family.name == row.badgeId) &&
          BadgeTier.values.any((tier) => tier.name == row.tier)) {
        ids.add('${row.badgeId}:${row.tier}');
      }
    }
    return ids;
  }

  Future<Map<BadgeFamily, ({BadgeTier tier, DateTime earnedAt})>>
  _earnedByFamily() async {
    final rows = await _database.select(_database.badgesEarned).get();
    final earned = <BadgeFamily, ({BadgeTier tier, DateTime earnedAt})>{};
    for (final row in rows) {
      final family = BadgeFamily.values.where(
        (item) => item.name == row.badgeId,
      );
      final tier = BadgeTier.values.where((item) => item.name == row.tier);
      if (family.isEmpty || tier.isEmpty) continue;
      final current = earned[family.first];
      if (current == null || tier.first.index > current.tier.index) {
        earned[family.first] = (tier: tier.first, earnedAt: row.earnedAt);
      }
    }
    return earned;
  }

  String _previousState(String encoded) {
    try {
      final json = jsonDecode(encoded);
      if (json is Map<String, dynamic>) {
        return json['state'] as String? ?? 'new';
      }
    } on FormatException {
      return 'new';
    }
    return 'new';
  }

  String _dateKey(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
