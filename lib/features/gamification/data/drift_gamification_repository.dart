import 'package:drift/drift.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/gamification/domain/badges.dart';
import 'package:rattha/features/gamification/domain/gamification_repository.dart';
import 'package:rattha/features/gamification/domain/gamification_summary.dart';
import 'package:rattha/features/gamification/domain/streak.dart' as sd;
import 'package:rattha/features/gamification/domain/xp.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';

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
      if (answeredCount > 0) {
        await _database
            .into(_database.xpEvents)
            .insertOnConflictUpdate(
              XpEventsCompanion.insert(
                id: 'session:${startedAt.toIso8601String()}',
                amount: xpSessionBonus,
                reason: 'session',
                createdAt: at,
              ),
            );
      }

      final dailyGoal = await _settings.dailyGoal();
      final today = await _statsForDay(_dateKey(at));
      final alreadyHit = today?.goalHit ?? false;
      var goalAwarded = false;
      final reviews = today?.reviews ?? 0;
      if (!alreadyHit && reviews >= dailyGoal && dailyGoal > 0) {
        await (_database.update(_database.dailyStats)
              ..where((row) => row.date.equals(_dateKey(at))))
            .write(const DailyStatsCompanion(goalHit: Value(true)));
        await _database
            .into(_database.xpEvents)
            .insertOnConflictUpdate(
              XpEventsCompanion.insert(
                id: 'goal:${_dateKey(at)}',
                amount: xpDailyGoalBonus,
                reason: 'goal',
                createdAt: at,
              ),
            );
        goalAwarded = true;
      }

      final stats = await _badgeStats();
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

  Future<BadgeStats> _badgeStats() async {
    final reviews = await _database.select(_database.reviewLogs).get();
    final days = <String>{};
    var nightOwl = 0;
    var earlyBird = 0;
    for (final review in reviews) {
      final local = review.reviewedAt.toLocal();
      days.add(_dateKey(local));
      if (local.hour >= 22 || local.hour < 4) nightOwl++;
      if (local.hour >= 4 && local.hour < 6) earlyBird++;
    }

    final daily = await _database.select(_database.dailyStats).get();
    final goalsHit = daily.where((row) => row.goalHit).length;
    final decks = await _database.select(_database.decks).get();
    final streak = await _loadStreak();
    final totalXp = await _totalXp();

    return BadgeStats(
      streakDays: streak.currentStreak,
      decksCreated: decks.length,
      goalsHit: goalsHit,
      nightOwlReviews: nightOwl,
      cardsReviewed: reviews.length,
      totalXp: totalXp,
      daysStudied: days.length,
      earlyBirdReviews: earlyBird,
    );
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

  String _dateKey(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
