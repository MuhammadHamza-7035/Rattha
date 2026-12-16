import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/study/domain/study_repository.dart' as study;
import 'package:uuid/uuid.dart';

class DriftStudyRepository implements study.StudyRepository {
  DriftStudyRepository(this._database);

  final AppDatabase _database;
  final Uuid _uuid = const Uuid();

  @override
  Future<List<study.StudyQueueGroup>> getQueueGroups({
    String? deckId,
    required DateTime now,
  }) async {
    final deckRows = await _database.select(_database.decks).get();
    final deckById = {for (final row in deckRows) row.id: row};
    final roots = deckId == null
        ? deckRows.where((row) => row.parentId == null).toList()
        : [
            if (deckById[deckId] case final root?)
              root
            else
              throw StateError('Deck not found: $deckId'),
          ];
    final noteRows = await _database.select(_database.notes).get();
    final noteDeck = {for (final note in noteRows) note.id: note.deckId};
    final noteTags = {for (final note in noteRows) note.id: note.tags};
    final cardRows = await _database.select(_database.cards).get();
    final cardsByDeck = <String, List<study.StudyCard>>{};
    final cardDeckIds = <String, String>{};
    for (final row in cardRows) {
      final owner = noteDeck[row.noteId];
      if (owner == null) continue;
      cardDeckIds[row.id] = owner;
      cardsByDeck
          .putIfAbsent(owner, () => [])
          .add(
            study.StudyCard(
              card: _cardFromRow(row),
              deckId: owner,
              tagsText: noteTags[row.noteId] ?? '',
            ),
          );
    }

    final logRows =
        await (_database.select(_database.reviewLogs)..where(
              (row) => row.reviewedAt.isSmallerThanValue(
                now.add(const Duration(days: 1)),
              ),
            ))
            .get();
    final nowDate = DateTime(now.year, now.month, now.day);
    final reviewCounts = <String, (int, int)>{};
    for (final log in logRows) {
      if (log.reviewedAt.isBefore(nowDate)) continue;
      final owner = cardDeckIds[log.cardId];
      if (owner == null) continue;
      final state = _decodePreviousCard(log.prevState).state;
      final prior = reviewCounts[owner] ?? (0, 0);
      reviewCounts[owner] = state == 'new'
          ? (prior.$1, prior.$2 + 1)
          : (prior.$1 + 1, prior.$2);
    }

    final groups = <study.StudyQueueGroup>[];
    for (final root in roots) {
      final scopeIds = _descendantIds(root.id, deckRows);
      final scopedCards = [for (final id in scopeIds) ...?cardsByDeck[id]];
      var reviewed = 0;
      var newReviewed = 0;
      for (final id in scopeIds) {
        final counts = reviewCounts[id] ?? (0, 0);
        reviewed += counts.$1;
        newReviewed += counts.$2;
      }
      groups.add(
        study.StudyQueueGroup(
          deckId: root.id,
          cards: List.unmodifiable(scopedCards),
          settings: await _effectiveSettings(root.id, deckById),
          reviewedToday: reviewed,
          newReviewedToday: newReviewed,
        ),
      );
    }
    return groups;
  }

  @override
  Future<study.CardWithSettings?> getCardWithSettings(String cardId) async {
    final row = await (_database.select(
      _database.cards,
    )..where((card) => card.id.equals(cardId))).getSingleOrNull();
    if (row == null) return null;
    final note = await (_database.select(
      _database.notes,
    )..where((entry) => entry.id.equals(row.noteId))).getSingle();
    final deck = await (_database.select(
      _database.decks,
    )..where((entry) => entry.id.equals(note.deckId))).getSingle();
    final decks = await _database.select(_database.decks).get();
    return study.CardWithSettings(
      card: _cardFromRow(row),
      settings: await _effectiveSettings(deck.id, {
        for (final item in decks) item.id: item,
      }),
    );
  }

  @override
  Future<String> recordAnswer({
    required Card previousCard,
    required Card scheduledCard,
    required study.Rating rating,
    required DateTime reviewedAt,
    required int durationMs,
  }) async {
    final id = _uuid.v4();
    await _database.transaction(() async {
      await (_database.update(_database.cards)
            ..where((row) => row.id.equals(scheduledCard.id)))
          .write(_cardCompanion(scheduledCard));
      await _database
          .into(_database.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              id: id,
              cardId: previousCard.id,
              rating: rating.index,
              reviewedAt: reviewedAt,
              durationMs: durationMs,
              prevState: _encodeCard(previousCard),
              xpGained: 0,
            ),
          );
      final date = _dateKey(reviewedAt);
      final current = await (_database.select(
        _database.dailyStats,
      )..where((row) => row.date.equals(date))).getSingleOrNull();
      final correct =
          rating == study.Rating.good || rating == study.Rating.easy;
      await _database
          .into(_database.dailyStats)
          .insertOnConflictUpdate(
            DailyStatsCompanion.insert(
              date: date,
              reviews: Value((current?.reviews ?? 0) + 1),
              correct: Value((current?.correct ?? 0) + (correct ? 1 : 0)),
              timeMs: Value((current?.timeMs ?? 0) + durationMs),
              goalHit: Value(current?.goalHit ?? false),
            ),
          );
    });
    return id;
  }

  @override
  Future<Card?> undoAnswer(String reviewLogId) async {
    return _database.transaction(() async {
      final latest =
          await (_database.select(_database.reviewLogs)
                ..orderBy([(row) => OrderingTerm.desc(row.reviewedAt)])
                ..limit(1))
              .getSingleOrNull();
      if (latest == null || latest.id != reviewLogId) return null;
      final restored = _decodePreviousCard(latest.prevState);
      await (_database.update(_database.cards)
            ..where((row) => row.id.equals(latest.cardId)))
          .write(_cardCompanion(restored));
      await (_database.delete(
        _database.reviewLogs,
      )..where((row) => row.id.equals(latest.id))).go();
      // P10 can identify an answer's XP event by using the review-log ID.
      await (_database.delete(
        _database.xpEvents,
      )..where((row) => row.id.equals(latest.id))).go();
      final date = _dateKey(latest.reviewedAt);
      final stats = await (_database.select(
        _database.dailyStats,
      )..where((row) => row.date.equals(date))).getSingleOrNull();
      if (stats != null) {
        final correct =
            latest.rating == study.Rating.good.index ||
            latest.rating == study.Rating.easy.index;
        final reviews = stats.reviews - 1;
        if (reviews <= 0) {
          await (_database.delete(
            _database.dailyStats,
          )..where((row) => row.date.equals(date))).go();
        } else {
          await (_database.update(
            _database.dailyStats,
          )..where((row) => row.date.equals(date))).write(
            DailyStatsCompanion(
              reviews: Value(reviews),
              correct: Value(
                (stats.correct - (correct ? 1 : 0)).clamp(0, stats.correct),
              ),
              timeMs: Value(
                (stats.timeMs - latest.durationMs).clamp(0, stats.timeMs),
              ),
            ),
          );
        }
      }
      return restored;
    });
  }

  @override
  Future<DateTime?> getNextDueTime({required DateTime now}) async {
    final row =
        await (_database.select(_database.cards)
              ..where(
                (card) =>
                    card.suspended.equals(false) &
                    card.due.isBiggerThanValue(now),
              )
              ..orderBy([(card) => OrderingTerm.asc(card.due)])
              ..limit(1))
            .getSingleOrNull();
    return row?.due;
  }

  @override
  Future<void> setSuspended(String cardId, {required bool suspended}) async {
    await (_database.update(_database.cards)
          ..where((row) => row.id.equals(cardId)))
        .write(CardsCompanion(suspended: Value(suspended)));
  }

  Future<DeckSettings> _effectiveSettings(
    String deckId,
    Map<String, DeckRow> decks,
  ) async {
    var current = decks[deckId];
    int? newPerDay;
    int? maxReviewsPerDay;
    bool? shuffleNew;
    bool? shuffleReviews;
    double? targetRetention;
    while (current != null) {
      final id = current.settingsId;
      if (id != null) {
        final setting = await (_database.select(
          _database.deckSettingsTable,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (setting != null) {
          newPerDay ??= setting.newPerDay;
          maxReviewsPerDay ??= setting.maxReviewsPerDay;
          shuffleNew ??= setting.shuffleNew;
          shuffleReviews ??= setting.shuffleReviews;
          targetRetention ??= setting.targetRetention;
        }
      }
      current = current.parentId == null ? null : decks[current.parentId];
    }
    return DeckSettings(
      newPerDay: newPerDay,
      maxReviewsPerDay: maxReviewsPerDay,
      shuffleNew: shuffleNew,
      shuffleReviews: shuffleReviews,
      targetRetention: targetRetention,
    );
  }

  Set<String> _descendantIds(String rootId, List<DeckRow> decks) {
    final result = <String>{rootId};
    final pending = <String>[rootId];
    while (pending.isNotEmpty) {
      final parent = pending.removeLast();
      for (final deck in decks.where((row) => row.parentId == parent)) {
        if (result.add(deck.id)) pending.add(deck.id);
      }
    }
    return result;
  }

  String _encodeCard(Card card) => jsonEncode({
    'id': card.id,
    'noteId': card.noteId,
    'direction': card.direction,
    'state': card.state,
    'due': card.due.toIso8601String(),
    'stability': card.stability,
    'difficulty': card.difficulty,
    'lastReview': card.lastReview?.toIso8601String(),
    'reps': card.reps,
    'lapses': card.lapses,
    'suspended': card.suspended,
    'learningStep': card.learningStep,
  });

  Card _decodePreviousCard(String encoded) {
    final map = jsonDecode(encoded) as Map<String, dynamic>;
    return Card(
      id: map['id'] as String,
      noteId: map['noteId'] as String,
      direction: map['direction'] as String,
      state: map['state'] as String,
      due: DateTime.parse(map['due'] as String),
      stability: (map['stability'] as num?)?.toDouble(),
      difficulty: (map['difficulty'] as num?)?.toDouble(),
      lastReview: map['lastReview'] == null
          ? null
          : DateTime.parse(map['lastReview'] as String),
      reps: map['reps'] as int,
      lapses: map['lapses'] as int,
      suspended: map['suspended'] as bool,
      learningStep: map['learningStep'] as int,
    );
  }

  Card _cardFromRow(CardRow row) => Card(
    id: row.id,
    noteId: row.noteId,
    direction: row.direction,
    state: row.state,
    due: row.due,
    stability: row.stability,
    difficulty: row.difficulty,
    lastReview: row.lastReview,
    reps: row.reps,
    lapses: row.lapses,
    suspended: row.suspended,
    learningStep: row.learningStep,
  );

  CardsCompanion _cardCompanion(Card card) => CardsCompanion(
    state: Value(card.state),
    due: Value(card.due),
    stability: Value(card.stability),
    difficulty: Value(card.difficulty),
    lastReview: Value(card.lastReview),
    reps: Value(card.reps),
    lapses: Value(card.lapses),
    suspended: Value(card.suspended),
    learningStep: Value(card.learningStep),
  );

  String _dateKey(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
