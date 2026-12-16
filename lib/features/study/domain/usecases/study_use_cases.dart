import 'dart:convert';
import 'dart:math';

import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/study/domain/scheduler.dart';
import 'package:rattha/features/study/domain/study_repository.dart';

class BuildStudyQueue {
  BuildStudyQueue(this._repository, {Random? random})
    : _random = random ?? Random();

  final StudyRepository _repository;
  final Random _random;

  Future<List<Card>> call({
    String? deckId,
    String? tag,
    bool allDue = false,
    bool ignoreDue = false,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final normalizedTag = tag == null ? null : _normalizeTag(tag);
    final groups = await _repository.getQueueGroups(
      deckId: allDue || normalizedTag != null ? null : deckId,
      now: currentTime,
    );
    final queue = <Card>[];
    for (final group in groups) {
      final eligible = group.cards
          .where(
            (entry) =>
                !entry.card.suspended &&
                (ignoreDue || !entry.card.due.isAfter(currentTime)) &&
                (normalizedTag == null ||
                    _parseTags(entry.tagsText).contains(normalizedTag)),
          )
          .toList();
      final reviews =
          eligible.where((entry) => entry.card.state != 'new').toList()
            ..sort((a, b) => a.card.due.compareTo(b.card.due));
      final newCards =
          eligible.where((entry) => entry.card.state == 'new').toList()
            ..sort((a, b) => a.card.due.compareTo(b.card.due));
      if (group.settings.shuffleReviews ?? false) reviews.shuffle(_random);
      if (group.settings.shuffleNew ?? false) newCards.shuffle(_random);

      final reviewLimit = group.settings.maxReviewsPerDay ?? 200;
      final newLimit = group.settings.newPerDay ?? 20;
      final allowedReviews = max(0, reviewLimit - group.reviewedToday);
      final allowedNew = max(0, newLimit - group.newReviewedToday);
      queue
        ..addAll(reviews.take(allowedReviews).map((entry) => entry.card))
        ..addAll(newCards.take(allowedNew).map((entry) => entry.card));
    }
    return List<Card>.unmodifiable(queue);
  }
}

/// Builds a short "Quick 5" session across every deck.
///
/// Takes up to [limit] due cards across all decks (oldest due first). When
/// fewer than [limit] cards are due, fills the remaining slots with new cards
/// while respecting each deck's daily new-card and review limits. Suspended
/// cards are excluded. An empty result means the study screen shows the
/// Nothing Due state.
class BuildQuickQueue {
  BuildQuickQueue(this._repository, {Random? random})
    : _random = random ?? Random();

  final StudyRepository _repository;
  final Random _random;

  Future<List<Card>> call({int limit = 5, DateTime? now}) async {
    final currentTime = now ?? DateTime.now();
    final groups = await _repository.getQueueGroups(now: currentTime);
    final reviews = <Card>[];
    final newCards = <Card>[];

    for (final group in groups) {
      final eligible = group.cards.where(
        (entry) =>
            !entry.card.suspended && !entry.card.due.isAfter(currentTime),
      );
      final groupReviews =
          eligible.where((entry) => entry.card.state != 'new').toList()
            ..sort((a, b) => a.card.due.compareTo(b.card.due));
      final groupNew =
          eligible.where((entry) => entry.card.state == 'new').toList()
            ..sort((a, b) => a.card.due.compareTo(b.card.due));
      if (group.settings.shuffleNew ?? false) groupNew.shuffle(_random);

      final reviewLimit = group.settings.maxReviewsPerDay ?? 200;
      final newLimit = group.settings.newPerDay ?? 20;
      final allowedReviews = max(0, reviewLimit - group.reviewedToday);
      final allowedNew = max(0, newLimit - group.newReviewedToday);
      reviews.addAll(
        groupReviews.take(allowedReviews).map((entry) => entry.card),
      );
      newCards.addAll(groupNew.take(allowedNew).map((entry) => entry.card));
    }

    // Oldest due first across every deck; new cards fill leftover slots.
    reviews.sort((a, b) => a.due.compareTo(b.due));
    final queue = <Card>[...reviews, ...newCards].take(limit).toList();
    return List<Card>.unmodifiable(queue);
  }
}

class AnswerCard {
  const AnswerCard(this._repository, this._scheduler);

  final StudyRepository _repository;
  final Scheduler _scheduler;

  Future<AnswerEvent?> call({
    required String cardId,
    required Rating rating,
    required DateTime now,
    int durationMs = 0,
    List<Duration> learningSteps = const [
      Duration(minutes: 1),
      Duration(minutes: 10),
    ],
  }) async {
    final cardAndSettings = await _repository.getCardWithSettings(cardId);
    if (cardAndSettings == null || cardAndSettings.card.suspended) return null;
    final previousCard = cardAndSettings.card;
    final result = _scheduler.apply(
      previousCard,
      rating,
      now,
      ScheduleParams(
        desiredRetention: cardAndSettings.settings.targetRetention ?? 0.9,
        learningSteps: learningSteps,
      ),
    );
    final id = await _repository.recordAnswer(
      previousCard: previousCard,
      scheduledCard: result.card,
      rating: rating,
      reviewedAt: now,
      durationMs: durationMs,
    );
    return AnswerEvent(
      reviewLogId: id,
      card: result.card,
      rating: rating,
      reviewedAt: now,
    );
  }
}

class UndoLastAnswer {
  const UndoLastAnswer(this._repository);

  final StudyRepository _repository;

  Future<Card?> call(String reviewLogId) => _repository.undoAnswer(reviewLogId);
}

class GetNextDueTime {
  const GetNextDueTime(this._repository);

  final StudyRepository _repository;

  Future<DateTime?> call({DateTime? now}) =>
      _repository.getNextDueTime(now: now ?? DateTime.now());
}

class SuspendCard {
  const SuspendCard(this._repository);

  final StudyRepository _repository;

  Future<void> call(String cardId, {bool suspended = true}) =>
      _repository.setSuspended(cardId, suspended: suspended);
}

String _normalizeTag(String value) => value.trim().toLowerCase();

/// Splits the note's stored tag text and normalizes (lowercase, trim).
List<String> _parseTags(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return const [];
  final values = <String>[];
  if (text.startsWith('[')) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is String) values.add(item);
        }
      }
    } on FormatException {
      values.addAll(text.split(','));
    }
  } else {
    values.addAll(text.split(','));
  }
  return [
    for (final value in values)
      for (final piece in value.split(','))
        if (piece.trim().isNotEmpty) piece.trim().toLowerCase(),
  ];
}
