import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';

/// One card + its note, as shown on screen 16.
class CardEditState {
  const CardEditState({required this.entry});

  final DeckCardEntry entry;

  Note get note => entry.note;

  Card get card => entry.card;

  bool get isSuspended => entry.card.suspended;

  CardEditState copyWith({DeckCardEntry? entry}) =>
      CardEditState(entry: entry ?? this.entry);
}

/// Loads, edits, suspends, and deletes a single card.
///
/// Saving goes through [CardRepository.updateNote], so a reversed note keeps
/// both of its cards (forward + reverse) attached to the updated content.
class CardEditNotifier extends AsyncNotifier<CardEditState> {
  CardEditNotifier(this.cardId);

  final String cardId;

  @override
  Future<CardEditState> build() async {
    final entry = await ref.watch(cardRepositoryProvider).findCard(cardId);
    if (entry == null) {
      throw StateError('Card not found: $cardId');
    }
    return CardEditState(entry: entry);
  }

  Future<void> save({
    required String question,
    required String answer,
    required String hint,
    required String source,
    required List<String> tags,
  }) async {
    final current = state.requireValue;
    final updated = current.note.copyWith(
      question: question.trim(),
      answer: answer.trim(),
      hint: hint.trim(),
      source: source.trim(),
      tags: tags,
      updatedAt: DateTime.now(),
    );
    await ref.read(cardRepositoryProvider).updateNote(updated);
    state = AsyncData(
      current.copyWith(
        entry: DeckCardEntry(card: current.card, note: updated),
      ),
    );
  }

  Future<void> toggleSuspended() async {
    final current = state.requireValue;
    final next = !current.card.suspended;
    await ref
        .read(cardRepositoryProvider)
        .setSuspended(current.card.id, suspended: next);
    state = AsyncData(
      current.copyWith(
        entry: DeckCardEntry(
          card: current.card.copyWith(suspended: next),
          note: current.note,
        ),
      ),
    );
  }

  /// Deletes the whole note, and with it both directions of a reversed pair.
  Future<void> deleteNote() async {
    final current = state.requireValue;
    await ref.read(cardRepositoryProvider).delete(current.note.id);
  }
}

final cardEditProvider = AsyncNotifierProvider.autoDispose
    .family<CardEditNotifier, CardEditState, String>(CardEditNotifier.new);
