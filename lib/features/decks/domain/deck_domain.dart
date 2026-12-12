/// Pure-Dart deck, note, and card contracts used by the local data layer.
class Deck {
  const Deck({
    required this.id,
    required this.name,
    required this.path,
    required this.createdAt,
    this.parentId,
    this.settingsId,
  });

  final String id;
  final String? parentId;
  final String name;
  final String path;
  final DateTime createdAt;
  final String? settingsId;

  Deck copyWith({
    String? id,
    String? parentId,
    String? name,
    String? path,
    DateTime? createdAt,
    String? settingsId,
  }) => Deck(
    id: id ?? this.id,
    parentId: parentId ?? this.parentId,
    name: name ?? this.name,
    path: path ?? this.path,
    createdAt: createdAt ?? this.createdAt,
    settingsId: settingsId ?? this.settingsId,
  );
}

/// Nullable values inherit independently from the nearest ancestor deck.
class DeckSettings {
  const DeckSettings({
    this.id,
    this.newPerDay,
    this.maxReviewsPerDay,
    this.shuffleNew,
    this.shuffleReviews,
    this.targetRetention,
  });

  final String? id;
  final int? newPerDay;
  final int? maxReviewsPerDay;
  final bool? shuffleNew;
  final bool? shuffleReviews;
  final double? targetRetention;

  DeckSettings copyWith({
    String? id,
    int? newPerDay,
    int? maxReviewsPerDay,
    bool? shuffleNew,
    bool? shuffleReviews,
    double? targetRetention,
  }) => DeckSettings(
    id: id ?? this.id,
    newPerDay: newPerDay ?? this.newPerDay,
    maxReviewsPerDay: maxReviewsPerDay ?? this.maxReviewsPerDay,
    shuffleNew: shuffleNew ?? this.shuffleNew,
    shuffleReviews: shuffleReviews ?? this.shuffleReviews,
    targetRetention: targetRetention ?? this.targetRetention,
  );
}

class DeckTreeNode {
  const DeckTreeNode({
    required this.deck,
    required this.dueCount,
    required this.newCount,
    required this.learningCount,
    this.children = const [],
  });

  final Deck deck;
  final int dueCount;
  final int newCount;
  final int learningCount;
  final List<DeckTreeNode> children;

  DeckTreeNode copyWith({
    Deck? deck,
    int? dueCount,
    int? newCount,
    int? learningCount,
    List<DeckTreeNode>? children,
  }) => DeckTreeNode(
    deck: deck ?? this.deck,
    dueCount: dueCount ?? this.dueCount,
    newCount: newCount ?? this.newCount,
    learningCount: learningCount ?? this.learningCount,
    children: children ?? this.children,
  );
}

class Note {
  const Note({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
    required this.tags,
    required this.reversed,
    required this.createdAt,
    required this.updatedAt,
    required this.contentHash,
    this.hint,
    this.source,
  });

  final String id;
  final String deckId;
  final String question;
  final String answer;
  final String? hint;
  final String? source;
  final List<String> tags;
  final bool reversed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String contentHash;

  Note copyWith({
    String? id,
    String? deckId,
    String? question,
    String? answer,
    String? hint,
    String? source,
    List<String>? tags,
    bool? reversed,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? contentHash,
  }) => Note(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    hint: hint ?? this.hint,
    source: source ?? this.source,
    tags: tags ?? this.tags,
    reversed: reversed ?? this.reversed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    contentHash: contentHash ?? this.contentHash,
  );
}

class Card {
  const Card({
    required this.id,
    required this.noteId,
    required this.direction,
    required this.state,
    required this.due,
    required this.reps,
    required this.lapses,
    required this.suspended,
    required this.learningStep,
    this.stability,
    this.difficulty,
    this.lastReview,
  });

  final String id;
  final String noteId;
  final String direction;
  final String state;
  final DateTime due;
  final double? stability;
  final double? difficulty;
  final DateTime? lastReview;
  final int reps;
  final int lapses;
  final bool suspended;
  final int learningStep;

  Card copyWith({
    String? id,
    String? noteId,
    String? direction,
    String? state,
    DateTime? due,
    double? stability,
    double? difficulty,
    DateTime? lastReview,
    int? reps,
    int? lapses,
    bool? suspended,
    int? learningStep,
  }) => Card(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    direction: direction ?? this.direction,
    state: state ?? this.state,
    due: due ?? this.due,
    stability: stability ?? this.stability,
    difficulty: difficulty ?? this.difficulty,
    lastReview: lastReview ?? this.lastReview,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    suspended: suspended ?? this.suspended,
    learningStep: learningStep ?? this.learningStep,
  );
}

abstract interface class DeckRepository {
  Stream<List<DeckTreeNode>> watchTree();
  Future<Deck> create(String name, {String? parentId});
  Future<void> rename(String deckId, String name);
  Future<void> delete(String deckId);
  Future<DeckSettings> getEffectiveSettings(String deckId);
  Future<void> updateSettings(String deckId, DeckSettings settings);
}

/// A card joined with the note that supplies its question / answer content.
///
/// Reversed notes own two cards (forward + reverse); both entries share the
/// same [note].
class DeckCardEntry {
  const DeckCardEntry({required this.card, required this.note});

  final Card card;
  final Note note;
}

abstract interface class CardRepository {
  Stream<List<Card>> watchByDeck(String deckId, {String? search, String? tag});

  /// Every card (both directions) of [deckId] with its note content.
  ///
  /// Deck Detail filters this list in presentation so the tag list and the
  /// total card count stay available while a search is active.
  Stream<List<DeckCardEntry>> watchDeckCards(String deckId);

  /// One card plus its note, or `null` when the card no longer exists.
  Future<DeckCardEntry?> findCard(String cardId);

  Future<Note> addNote(Note note);
  Future<void> updateNote(Note note);
  Future<void> delete(String noteId);
  Future<void> setSuspended(String cardId, {required bool suspended});
  Future<Note?> findByContentHash(String contentHash);
}
