import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:uuid/uuid.dart';

class DriftDeckRepository implements DeckRepository {
  DriftDeckRepository(this._database);

  final AppDatabase _database;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<DeckTreeNode>> watchTree() {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final query = _database.customSelect(
      '''
      WITH RECURSIVE descendants(root_id, deck_id) AS (
        SELECT id, id FROM decks
        UNION ALL
        SELECT descendants.root_id, child.id
        FROM descendants
        JOIN decks child ON child.parent_id = descendants.deck_id
      )
      SELECT d.id AS deck_id, d.parent_id, d.name, d.path,
             d.created_at, d.settings_id,
             COUNT(CASE WHEN c.id IS NOT NULL
                   AND c.state != 'new' AND c.due <= ? AND c.suspended = 0
                   THEN 1 END) AS due_count,
             COUNT(CASE WHEN c.id IS NOT NULL
                   AND c.state = 'new' AND c.suspended = 0
                   THEN 1 END) AS new_count,
             COUNT(CASE WHEN c.id IS NOT NULL
                   AND c.state = 'learning' AND c.suspended = 0
                   THEN 1 END) AS learning_count
      FROM decks d
      JOIN descendants ON descendants.root_id = d.id
      LEFT JOIN notes n ON n.deck_id = descendants.deck_id
      LEFT JOIN cards c ON c.note_id = n.id
      GROUP BY d.id
      ORDER BY d.name COLLATE NOCASE
      ''',
      variables: [Variable<int>(nowSeconds)],
      readsFrom: {_database.decks, _database.notes, _database.cards},
    );
    return query.watch().map((rows) {
      final decks = <String, Deck>{};
      final counts = <String, (int, int, int)>{};
      for (final row in rows) {
        final id = row.read<String>('deck_id');
        final parentId = row.readNullable<String>('parent_id');
        final createdSeconds = row.read<int>('created_at');
        decks[id] = Deck(
          id: id,
          parentId: parentId,
          name: row.read<String>('name'),
          path: row.read<String>('path'),
          createdAt: DateTime.fromMillisecondsSinceEpoch(createdSeconds * 1000),
          settingsId: row.readNullable<String>('settings_id'),
        );
        counts[id] = (
          row.read<int>('due_count'),
          row.read<int>('new_count'),
          row.read<int>('learning_count'),
        );
      }

      final children = <String?, List<String>>{};
      for (final deck in decks.values) {
        children.putIfAbsent(deck.parentId, () => []).add(deck.id);
      }

      DeckTreeNode buildNode(String id) {
        final deck = decks[id]!;
        final deckCounts = counts[id]!;
        return DeckTreeNode(
          deck: deck,
          dueCount: deckCounts.$1,
          newCount: deckCounts.$2,
          learningCount: deckCounts.$3,
          children: [
            for (final childId in children[id] ?? const <String>[])
              buildNode(childId),
          ],
        );
      }

      return [
        for (final id in children[null] ?? const <String>[]) buildNode(id),
      ];
    });
  }

  @override
  Future<Deck> create(String name, {String? parentId}) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    var path = name;
    if (parentId != null) {
      final parent = await (_database.select(
        _database.decks,
      )..where((deck) => deck.id.equals(parentId))).getSingle();
      path = '${parent.path}::$name';
    }
    final deck = Deck(
      id: id,
      parentId: parentId,
      name: name,
      path: path,
      createdAt: now,
    );
    await _database.into(_database.decks).insert(_deckCompanion(deck));
    return deck;
  }

  @override
  Future<void> rename(String deckId, String name) async {
    await _database.transaction(() async {
      final deck = await (_database.select(
        _database.decks,
      )..where((row) => row.id.equals(deckId))).getSingle();
      final newPath = deck.parentId == null
          ? name
          : '${await _pathOf(deck.parentId!)}::$name';
      final oldPath = deck.path;
      await (_database.update(_database.decks)
            ..where((row) => row.id.equals(deckId)))
          .write(DecksCompanion(name: Value(name), path: Value(newPath)));
      final descendants = await _database.select(_database.decks).get();
      for (final child in descendants) {
        if (child.path.startsWith('$oldPath::')) {
          await (_database.update(
            _database.decks,
          )..where((row) => row.id.equals(child.id))).write(
            DecksCompanion(
              path: Value('$newPath${child.path.substring(oldPath.length)}'),
            ),
          );
        }
      }
    });
  }

  Future<String> _pathOf(String deckId) async => (await (_database.select(
    _database.decks,
  )..where((deck) => deck.id.equals(deckId))).getSingle()).path;

  @override
  Future<void> delete(String deckId) async {
    await _database.transaction(() async {
      final root = await (_database.select(
        _database.decks,
      )..where((deck) => deck.id.equals(deckId))).getSingle();
      final descendants = await _database.select(_database.decks).get();
      final subtreeById = <String, DeckRow>{root.id: root};
      final pending = <String>[root.id];
      while (pending.isNotEmpty) {
        final parentId = pending.removeLast();
        for (final child in descendants.where(
          (deck) => deck.parentId == parentId,
        )) {
          if (subtreeById.containsKey(child.id)) continue;
          subtreeById[child.id] = child;
          pending.add(child.id);
        }
      }
      final subtree = subtreeById.values.toList();
      final deckIds = subtree.map((deck) => deck.id).toSet();
      final settingsIds = subtree
          .map((deck) => deck.settingsId)
          .whereType<String>()
          .toSet();
      final noteRows = await (_database.select(
        _database.notes,
      )..where((note) => note.deckId.isIn(deckIds))).get();
      final noteIds = noteRows.map((note) => note.id).toSet();
      final cardRows = await (_database.select(
        _database.cards,
      )..where((card) => card.noteId.isIn(noteIds))).get();
      final cardIds = cardRows.map((card) => card.id).toSet();

      if (cardIds.isNotEmpty) {
        await (_database.delete(
          _database.reviewLogs,
        )..where((log) => log.cardId.isIn(cardIds))).go();
        await (_database.delete(
          _database.cards,
        )..where((card) => card.id.isIn(cardIds))).go();
      }
      if (noteIds.isNotEmpty) {
        await (_database.delete(
          _database.notes,
        )..where((note) => note.id.isIn(noteIds))).go();
      }
      await (_database.delete(
        _database.decks,
      )..where((deck) => deck.id.isIn(deckIds))).go();
      if (settingsIds.isNotEmpty) {
        await (_database.delete(
          _database.deckSettingsTable,
        )..where((settings) => settings.id.isIn(settingsIds))).go();
      }
    });
  }

  @override
  Future<DeckSettings> getEffectiveSettings(String deckId) async {
    final decks = await _database.select(_database.decks).get();
    final byId = {for (final deck in decks) deck.id: deck};
    var cursor = byId[deckId];
    if (cursor == null) throw StateError('Deck not found: $deckId');

    String? id;
    int? newPerDay;
    int? maxReviewsPerDay;
    bool? shuffleNew;
    bool? shuffleReviews;
    double? targetRetention;
    while (cursor != null) {
      final settingsId = cursor.settingsId;
      if (settingsId != null) {
        final settings = await (_database.select(
          _database.deckSettingsTable,
        )..where((row) => row.id.equals(settingsId))).getSingleOrNull();
        if (settings != null) {
          id ??= settings.id;
          newPerDay ??= settings.newPerDay;
          maxReviewsPerDay ??= settings.maxReviewsPerDay;
          shuffleNew ??= settings.shuffleNew;
          shuffleReviews ??= settings.shuffleReviews;
          targetRetention ??= settings.targetRetention;
        }
      }
      cursor = cursor.parentId == null ? null : byId[cursor.parentId];
    }
    return DeckSettings(
      id: id,
      newPerDay: newPerDay,
      maxReviewsPerDay: maxReviewsPerDay,
      shuffleNew: shuffleNew,
      shuffleReviews: shuffleReviews,
      targetRetention: targetRetention,
    );
  }

  @override
  Future<void> updateSettings(String deckId, DeckSettings settings) async {
    final deck = await (_database.select(
      _database.decks,
    )..where((row) => row.id.equals(deckId))).getSingle();
    final id = deck.settingsId ?? _uuid.v4();
    final companion = DeckSettingsTableCompanion.insert(
      id: id,
      newPerDay: Value(settings.newPerDay),
      maxReviewsPerDay: Value(settings.maxReviewsPerDay),
      shuffleNew: Value(settings.shuffleNew),
      shuffleReviews: Value(settings.shuffleReviews),
      targetRetention: Value(settings.targetRetention),
    );
    await _database.transaction(() async {
      await _database
          .into(_database.deckSettingsTable)
          .insertOnConflictUpdate(companion);
      if (deck.settingsId == null) {
        await (_database.update(_database.decks)
              ..where((row) => row.id.equals(deckId)))
            .write(DecksCompanion(settingsId: Value(id)));
      }
    });
  }

  DecksCompanion _deckCompanion(Deck deck) => DecksCompanion.insert(
    id: deck.id,
    parentId: Value(deck.parentId),
    name: deck.name,
    path: deck.path,
    createdAt: deck.createdAt,
    settingsId: Value(deck.settingsId),
  );
}

class DriftCardRepository implements CardRepository {
  DriftCardRepository(this._database);

  final AppDatabase _database;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<Card>> watchByDeck(String deckId, {String? search, String? tag}) {
    final query = _database.select(_database.cards).join([
      innerJoin(
        _database.notes,
        _database.notes.id.equalsExp(_database.cards.noteId),
      ),
    ])..where(_database.notes.deckId.equals(deckId));
    return query.watch().map((rows) {
      final needle = search?.trim().toLowerCase();
      final selectedTag = tag?.trim().toLowerCase();
      return [
        for (final row in rows)
          if (_matches(row.readTable(_database.notes), needle, selectedTag))
            _cardFromRow(row.readTable(_database.cards)),
      ];
    });
  }

  bool _matches(NoteRow note, String? search, String? tag) {
    final tags = (jsonDecode(note.tags) as List<dynamic>)
        .map((value) => value.toString().toLowerCase())
        .toSet();
    if (tag != null && !tags.contains(tag)) return false;
    if (search == null || search.isEmpty) return true;
    final needle = search.toLowerCase();
    return [
      note.question,
      note.answer,
      note.hint,
      note.source,
    ].whereType<String>().any((field) => field.toLowerCase().contains(needle));
  }

  @override
  Stream<List<DeckCardEntry>> watchDeckCards(String deckId) {
    final query =
        _database.select(_database.cards).join([
            innerJoin(
              _database.notes,
              _database.notes.id.equalsExp(_database.cards.noteId),
            ),
          ])
          ..where(_database.notes.deckId.equals(deckId))
          ..orderBy([
            OrderingTerm.asc(_database.notes.createdAt),
            OrderingTerm.asc(_database.cards.direction),
          ]);
    return query.watch().map((rows) => [for (final row in rows) _entry(row)]);
  }

  @override
  Future<DeckCardEntry?> findCard(String cardId) async {
    final query = _database.select(_database.cards).join([
      innerJoin(
        _database.notes,
        _database.notes.id.equalsExp(_database.cards.noteId),
      ),
    ])..where(_database.cards.id.equals(cardId));
    final row = await query.getSingleOrNull();
    return row == null ? null : _entry(row);
  }

  DeckCardEntry _entry(TypedResult row) => DeckCardEntry(
    card: _cardFromRow(row.readTable(_database.cards)),
    note: _noteFromRow(row.readTable(_database.notes)),
  );

  @override
  Future<Note> addNote(Note note) async {
    final id = note.id.isEmpty ? _uuid.v4() : note.id;
    final now = note.updatedAt;
    final storedNote = note.copyWith(id: id, updatedAt: now);
    await _database.transaction(() async {
      await _database.into(_database.notes).insert(_noteCompanion(storedNote));
      await _insertCard(id, 'forward');
      if (storedNote.reversed) await _insertCard(id, 'reverse');
    });
    return storedNote;
  }

  Future<void> _insertCard(String noteId, String direction) async {
    await _database
        .into(_database.cards)
        .insert(
          CardsCompanion.insert(
            id: _uuid.v4(),
            noteId: noteId,
            direction: direction,
            state: 'new',
            due: DateTime.now(),
          ),
        );
  }

  @override
  Future<void> updateNote(Note note) async {
    await _database.transaction(() async {
      await (_database.update(
        _database.notes,
      )..where((row) => row.id.equals(note.id))).write(
        _noteCompanion(note).copyWith(updatedAt: Value(DateTime.now())),
      );
      final currentCards = await (_database.select(
        _database.cards,
      )..where((row) => row.noteId.equals(note.id))).get();
      final hasReverse = currentCards.any(
        (card) => card.direction == 'reverse',
      );
      if (note.reversed && !hasReverse) {
        await _insertCard(note.id, 'reverse');
      } else if (!note.reversed && hasReverse) {
        await (_database.delete(_database.cards)..where(
              (row) =>
                  row.noteId.equals(note.id) & row.direction.equals('reverse'),
            ))
            .go();
      }
    });
  }

  @override
  Future<void> delete(String noteId) async {
    // Foreign-key cascades are not guaranteed on every platform, so remove
    // the cards and their review logs explicitly.
    await _database.transaction(() async {
      final cardRows = await (_database.select(
        _database.cards,
      )..where((card) => card.noteId.equals(noteId))).get();
      final cardIds = cardRows.map((card) => card.id).toSet();
      if (cardIds.isNotEmpty) {
        await (_database.delete(
          _database.reviewLogs,
        )..where((log) => log.cardId.isIn(cardIds))).go();
        await (_database.delete(
          _database.cards,
        )..where((card) => card.id.isIn(cardIds))).go();
      }
      await (_database.delete(
        _database.notes,
      )..where((note) => note.id.equals(noteId))).go();
    });
  }

  @override
  Future<void> setSuspended(String cardId, {required bool suspended}) async {
    await (_database.update(_database.cards)
          ..where((card) => card.id.equals(cardId)))
        .write(CardsCompanion(suspended: Value(suspended)));
  }

  @override
  Future<Note?> findByContentHash(String contentHash) async {
    final note = await (_database.select(
      _database.notes,
    )..where((row) => row.contentHash.equals(contentHash))).getSingleOrNull();
    return note == null ? null : _noteFromRow(note);
  }

  NotesCompanion _noteCompanion(Note note) => NotesCompanion.insert(
    id: note.id,
    deckId: note.deckId,
    question: note.question,
    answer: note.answer,
    hint: Value(note.hint),
    source: Value(note.source),
    tags: jsonEncode(note.tags),
    reversed: Value(note.reversed),
    createdAt: note.createdAt,
    updatedAt: note.updatedAt,
    contentHash: note.contentHash,
  );
}

Note _noteFromRow(NoteRow row) => Note(
  id: row.id,
  deckId: row.deckId,
  question: row.question,
  answer: row.answer,
  hint: row.hint,
  source: row.source,
  tags: (jsonDecode(row.tags) as List<dynamic>)
      .map((value) => value.toString())
      .toList(growable: false),
  reversed: row.reversed,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  contentHash: row.contentHash,
);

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
