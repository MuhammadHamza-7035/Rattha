import 'dart:convert';

import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/gamification/domain/badge_metrics.dart';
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
    final notes = await _database.select(_database.notes).get();
    final noteTags = {for (final note in notes) note.id: note.tags};
    final cardNote = {for (final card in cards) card.id: card.noteId};
    return ProfileStatsSnapshot(
      reviews: [
        for (final log in logs)
          ProfileReviewEntry(
            reviewedAt: log.reviewedAt,
            rating: log.rating,
            previousState: _previousState(log.prevState),
            cardId: log.cardId,
            tagsText: noteTags[cardNote[log.cardId]] ?? '',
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
    final cards = await _database.select(_database.cards).get();
    final notes = await _database.select(_database.notes).get();
    final decks = await _database.select(_database.decks).get();
    final daily = await _database.select(_database.dailyStats).get();
    final streak = await (_database.select(
      _database.streakState,
    )..where((row) => row.id.equals('default'))).getSingleOrNull();
    final rootDecks = _rootDeckByCardId(
      cards: cards,
      notes: notes,
      decks: decks,
    );

    return computeBadgeStats(
      reviews: [
        for (final log in logs)
          () {
            final previous = _parsePreviousState(log.prevState);
            return BadgeReviewEntry(
              cardId: log.cardId,
              rating: log.rating,
              reviewedAt: log.reviewedAt,
              durationMs: log.durationMs,
              previousState: previous.state,
              previousInterval: previous.interval,
              rootDeckId: rootDecks[log.cardId],
            );
          }(),
      ],
      cards: [
        for (final card in cards)
          BadgeCardEntry(
            id: card.id,
            state: card.state,
            due: card.due,
            lastReview: card.lastReview,
          ),
      ],
      dailyStats: [
        for (final row in daily)
          BadgeDailyStatEntry(date: row.date, goalHit: row.goalHit),
      ],
      now: DateTime.now(),
      storedBestStreak: streak?.bestStreak ?? 0,
    );
  }

  Map<String, String> _rootDeckByCardId({
    required List<CardRow> cards,
    required List<NoteRow> notes,
    required List<DeckRow> decks,
  }) {
    final deckById = {for (final deck in decks) deck.id: deck};
    final rootByDeck = <String, String>{};
    String rootFor(String deckId) {
      final cached = rootByDeck[deckId];
      if (cached != null) return cached;
      var current = deckById[deckId];
      final visited = <String>{};
      while (current != null &&
          current.parentId != null &&
          visited.add(current.id)) {
        final parent = deckById[current.parentId!];
        if (parent == null) break;
        current = parent;
      }
      final rootId = current?.id ?? deckId;
      rootByDeck[deckId] = rootId;
      return rootId;
    }

    final noteDeck = {for (final note in notes) note.id: note.deckId};
    final result = <String, String>{};
    for (final card in cards) {
      final deckId = noteDeck[card.noteId];
      if (deckId == null) continue;
      result[card.id] = rootFor(deckId);
    }
    return result;
  }

  ({String state, Duration? interval}) _parsePreviousState(String encoded) {
    try {
      final json = jsonDecode(encoded);
      if (json is Map<String, dynamic>) {
        final state = json['state'] is String ? json['state'] as String : 'new';
        final due = json['due'] is String
            ? DateTime.tryParse(json['due'] as String)
            : null;
        final lastReview = json['lastReview'] is String
            ? DateTime.tryParse(json['lastReview'] as String)
            : null;
        return (
          state: state,
          interval: due == null || lastReview == null
              ? null
              : due.difference(lastReview),
        );
      }
    } on FormatException {
      // Old or malformed snapshots fall back to a neutral state.
    }
    return (state: 'new', interval: null);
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
}
