import 'package:rattha/features/decks/domain/deck_domain.dart';

/// One candidate card plus its owning deck in a selected study scope.
class StudyCard {
  const StudyCard({
    required this.card,
    required this.deckId,
    this.tagsText = '',
  });

  final Card card;
  final String deckId;

  /// Raw tag text of the card's note (JSON or comma-separated).
  final String tagsText;
}

/// Candidates and limits for one selected deck and all of its descendants.
class StudyQueueGroup {
  const StudyQueueGroup({
    required this.deckId,
    required this.cards,
    required this.settings,
    required this.reviewedToday,
    required this.newReviewedToday,
  });

  final String deckId;
  final List<StudyCard> cards;
  final DeckSettings settings;
  final int reviewedToday;
  final int newReviewedToday;
}

class CardWithSettings {
  const CardWithSettings({required this.card, required this.settings});

  final Card card;
  final DeckSettings settings;
}

class AnswerEvent {
  const AnswerEvent({
    required this.reviewLogId,
    required this.card,
    required this.rating,
    required this.reviewedAt,
  });

  final String reviewLogId;
  final Card card;
  final Rating rating;
  final DateTime reviewedAt;
}

enum Rating { again, hard, good, easy }

/// Persistence contract for the study engine. Implementations keep each answer
/// and its undo data in the same Drift transaction.
abstract interface class StudyRepository {
  Future<List<StudyQueueGroup>> getQueueGroups({
    String? deckId,
    required DateTime now,
  });

  Future<CardWithSettings?> getCardWithSettings(String cardId);

  Future<String> recordAnswer({
    required Card previousCard,
    required Card scheduledCard,
    required Rating rating,
    required DateTime reviewedAt,
    required int durationMs,
  });

  Future<Card?> undoAnswer(String reviewLogId);

  Future<DateTime?> getNextDueTime({required DateTime now});

  Future<void> setSuspended(String cardId, {required bool suspended});
}
