import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/gamification/domain/badge_metrics.dart';
import 'package:rattha/features/gamification/domain/badges.dart';
import 'package:rattha/features/gamification/domain/gamification_repository.dart';
import 'package:rattha/features/gamification/domain/gamification_summary.dart';
import 'package:rattha/features/gamification/domain/streak.dart' as sd;
import 'package:rattha/features/gamification/domain/xp.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drift-backed gamification engine.
///
/// Uses the tables that already exist from P03: `xp_events`, `daily_stats`,
/// `badges_earned`, `streak_state`, plus `review_logs` and `decks` for badge
/// counters. No schema change is needed.
class DriftGamificationRepository implements GamificationRepository {
  DriftGamificationRepository(
    this._database,
    this._settings, {
    this.clock = const sd.SystemClock(),
  });

  static const _streakId = 'default';

  final AppDatabase _database;
  final SettingsRepository _settings;
  final sd.Clock clock;

  @override
  Future<GamificationSummary> getSummary() async {
    final now = clock.now();
    final totalXp = await _totalXp();
    final progress = xpProgressFor(totalXp);
    final streak = await _loadStreak();
    final today = await _statsForDay(_dateKey(now));
    final dailyGoal = await _settings.dailyGoal();

    return GamificationSummary(
      level: progress.level,
      xpInLevel: progress.xpInLevel,
      xpForNextLevel: progress.xpForNextLevel,
      streakDays: streak.currentStreak,
      dailyGoalDone: today?.reviews ?? 0,
      dailyGoalTarget: dailyGoal,
    );
  }

  @override
  Future<GamificationSnapshot> snapshot() async {
    final totalXp = await _totalXp();
    final progress = xpProgressFor(totalXp);
    final streak = await _loadStreak();
    return GamificationSnapshot(
      totalXp: totalXp,
      level: progress.level,
      streakDays: streak.currentStreak,
    );
  }

  @override
  Future<List<sd.StreakEvent>> resolvePendingStreak(DateTime now) async {
    final state = await _loadStreak();
    if (state.lastReviewDate == null) return const [];
    final transition = sd.resolvePendingStreak(state, now);
    if (transition.events.isEmpty &&
        transition.state.lastReviewDate == state.lastReviewDate) {
      return const [];
    }
    await _saveStreak(transition.state);
    return transition.events;
  }

  @override
  Future<RecordedAnswer> recordAnswerXp({
    required String reviewLogId,
    required XpRating rating,
    required bool firstViewOfNewCard,
    required DateTime at,
  }) async {
    final amount = xpForAnswer(rating, firstViewOfNewCard: firstViewOfNewCard);

    return _database.transaction(() async {
      await _database
          .into(_database.xpEvents)
          .insertOnConflictUpdate(
            XpEventsCompanion.insert(
              id: reviewLogId,
              amount: amount,
              reason: 'answer',
              createdAt: at,
            ),
          );
      await (_database.update(_database.reviewLogs)
            ..where((row) => row.id.equals(reviewLogId)))
          .write(ReviewLogsCompanion(xpGained: Value(amount)));

      final state = await _loadStreak();
      final transition = sd.recordReviewDay(state, at);
      await _saveStreak(transition.state);
      return RecordedAnswer(xp: amount, streakEvents: transition.events);
    });
  }

  @override
  Future<SessionGamificationResult> finishSession({
    required GamificationSnapshot start,
    required int answeredCount,
    required DateTime startedAt,
    required DateTime at,
  }) async {
    return _database.transaction(() async {
      // XP rules for Quick 5 (and any repeated session):
      // - every answer still earns its normal per-answer XP (plus first-view
      //   bonus) and counts toward the daily goal and streak;
      // - the +20 session bonus is awarded only for the FIRST completed
      //   session of each local calendar day, keyed by the date, so a Quick 5
      //   mini-session cannot be farmed for extra session XP;
      // - the +50 daily-goal bonus is already once per local day.
      final dateKey = _dateKey(at);
      final sessionId = 'session:$dateKey';
      if (answeredCount > 0) {
        final existingSession = await (_database.select(
          _database.xpEvents,
        )..where((row) => row.id.equals(sessionId))).getSingleOrNull();
        if (existingSession == null) {
          await _database
              .into(_database.xpEvents)
              .insertOnConflictUpdate(
                XpEventsCompanion.insert(
                  id: sessionId,
                  amount: xpSessionBonus,
                  reason: 'session',
                  createdAt: at,
                ),
              );
        }
      }

      final dailyGoal = await _settings.dailyGoal();
      final today = await _statsForDay(dateKey);
      final alreadyHit = today?.goalHit ?? false;
      var goalAwarded = false;
      final reviews = today?.reviews ?? 0;
      if (!alreadyHit && reviews >= dailyGoal && dailyGoal > 0) {
        await (_database.update(_database.dailyStats)
              ..where((row) => row.date.equals(dateKey)))
            .write(const DailyStatsCompanion(goalHit: Value(true)));
        await _database
            .into(_database.xpEvents)
            .insertOnConflictUpdate(
              XpEventsCompanion.insert(
                id: 'goal:$dateKey',
                amount: xpDailyGoalBonus,
                reason: 'goal',
                createdAt: at,
              ),
            );
        goalAwarded = true;
      }

      final stats = await _badgeStats(at);
      final earned = await _earnedBadgeTiers();
      final awards = evaluateBadges(stats, earned: earned);
      for (final award in awards) {
        await _database
            .into(_database.badgesEarned)
            .insertOnConflictUpdate(
              BadgesEarnedCompanion.insert(
                id: 'badge:${award.family.name}:${award.tier.name}',
                badgeId: award.family.name,
                tier: award.tier.name,
                earnedAt: at,
              ),
            );
      }

      final totalXp = await _totalXp();
      final streak = await _loadStreak();
      return SessionGamificationResult(
        xpEarned: totalXp - start.totalXp,
        levelFrom: start.level,
        levelTo: levelFromXp(totalXp),
        streakDays: streak.currentStreak,
        newBadges: awards,
        goalHit: goalAwarded,
      );
    });
  }

  @override
  Future<void> reconcileBadgesIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(LocalStorageKeys.badgesTableVersion) ?? 0;
    if (stored >= badgesTableVersion) return;

    final now = clock.now();
    await _database.transaction(() async {
      final stats = await _badgeStats(now);
      final rows = await _database.select(_database.badgesEarned).get();
      final kept = <BadgeFamily, BadgeTier>{};
      for (final row in rows) {
        final family = _familyByName(row.badgeId);
        final tier = _tierByName(row.tier);
        final threshold = family == null || tier == null
            ? null
            : thresholdFor(family, tier);
        if (family == null ||
            tier == null ||
            threshold == null ||
            stats.valueFor(family) < threshold) {
          await (_database.delete(
            _database.badgesEarned,
          )..where((entry) => entry.id.equals(row.id))).go();
          continue;
        }
        final current = kept[family];
        if (current == null || tier.index > current.index) {
          kept[family] = tier;
        }
      }

      for (final spec in badgeFamilies) {
        final reached = highestTierReached(
          spec.family,
          stats.valueFor(spec.family),
        );
        if (reached == null) continue;
        final current = kept[spec.family];
        if (current != null && current.index >= reached.index) continue;
        await _database
            .into(_database.badgesEarned)
            .insertOnConflictUpdate(
              BadgesEarnedCompanion.insert(
                id: 'badge:${spec.family.name}:${reached.name}',
                badgeId: spec.family.name,
                tier: reached.name,
                earnedAt: now,
              ),
            );
      }
    });

    await prefs.setInt(LocalStorageKeys.badgesTableVersion, badgesTableVersion);
  }

  Future<int> _totalXp() async {
    final rows = await _database.select(_database.xpEvents).get();
    return rows.fold<int>(0, (sum, row) => sum + row.amount);
  }

  Future<sd.StreakState> _loadStreak() async {
    final row = await (_database.select(
      _database.streakState,
    )..where((entry) => entry.id.equals(_streakId))).getSingleOrNull();
    if (row == null) return const sd.StreakState();
    final lastReviewDate = row.lastReviewDate;
    return sd.StreakState(
      currentStreak: row.currentStreak,
      bestStreak: row.bestStreak,
      lastReviewDate: lastReviewDate == null
          ? null
          : sd.localDay(DateTime.parse(lastReviewDate)),
      freezes: row.freezes,
    );
  }

  Future<void> _saveStreak(sd.StreakState state) async {
    final lastReviewDate = state.lastReviewDate;
    await _database
        .into(_database.streakState)
        .insertOnConflictUpdate(
          StreakStateCompanion.insert(
            id: _streakId,
            currentStreak: Value(state.currentStreak),
            bestStreak: Value(state.bestStreak),
            lastReviewDate: Value(
              lastReviewDate == null ? null : _dateKey(lastReviewDate),
            ),
            freezes: Value(state.freezes),
          ),
        );
  }

  Future<DailyStat?> _statsForDay(String dateKey) {
    return (_database.select(
      _database.dailyStats,
    )..where((row) => row.date.equals(dateKey))).getSingleOrNull();
  }

  Future<BadgeStats> _badgeStats(DateTime now) async {
    final reviewRows = await _database.select(_database.reviewLogs).get();
    final cardRows = await _database.select(_database.cards).get();
    final noteRows = await _database.select(_database.notes).get();
    final deckRows = await _database.select(_database.decks).get();
    final dailyRows = await _database.select(_database.dailyStats).get();
    final streak = await _loadStreak();
    final rootDecks = _rootDeckByCardId(
      cards: cardRows,
      notes: noteRows,
      decks: deckRows,
    );

    return computeBadgeStats(
      reviews: [
        for (final row in reviewRows)
          () {
            final previous = _parsePreviousState(row.prevState);
            return BadgeReviewEntry(
              cardId: row.cardId,
              rating: row.rating,
              reviewedAt: row.reviewedAt,
              durationMs: row.durationMs,
              previousState: previous.state,
              previousInterval: previous.interval,
              rootDeckId: rootDecks[row.cardId],
            );
          }(),
      ],
      cards: [
        for (final row in cardRows)
          BadgeCardEntry(
            id: row.id,
            state: row.state,
            due: row.due,
            lastReview: row.lastReview,
          ),
      ],
      dailyStats: [
        for (final row in dailyRows)
          BadgeDailyStatEntry(date: row.date, goalHit: row.goalHit),
      ],
      now: now,
      storedBestStreak: streak.bestStreak,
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

  Future<Map<BadgeFamily, BadgeTier>> _earnedBadgeTiers() async {
    final rows = await _database.select(_database.badgesEarned).get();
    final earned = <BadgeFamily, BadgeTier>{};
    for (final row in rows) {
      final family = _familyByName(row.badgeId);
      final tier = _tierByName(row.tier);
      if (family == null || tier == null) continue;
      final current = earned[family];
      if (current == null || tier.index > current.index) {
        earned[family] = tier;
      }
    }
    return earned;
  }

  BadgeFamily? _familyByName(String name) {
    for (final family in BadgeFamily.values) {
      if (family.name == name) return family;
    }
    return null;
  }

  BadgeTier? _tierByName(String name) {
    for (final tier in BadgeTier.values) {
      if (tier.name == name) return tier;
    }
    return null;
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

  String _dateKey(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
