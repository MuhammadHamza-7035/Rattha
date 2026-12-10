import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';
import 'package:uuid/uuid.dart';

class DriftImportRepository implements ImportRepository {
  DriftImportRepository(this._database);

  final AppDatabase _database;
  final Uuid _uuid = const Uuid();

  @override
  Future<Set<String>> existingQuestionHashes(String deckPath) async {
    final matchingDecks = await (_database.select(
      _database.decks,
    )..where((deck) => deck.path.equals(deckPath))).get();
    if (matchingDecks.isEmpty) return <String>{};
    final deckIds = matchingDecks.map((deck) => deck.id).toSet();
    final notes = await (_database.select(
      _database.notes,
    )..where((note) => note.deckId.isIn(deckIds))).get();
    return notes.map((note) => note.contentHash).toSet();
  }

  @override
  Future<ImportCommitResult> commitImport(
    ImportPreview preview,
    ImportOptions options,
  ) => _database.transaction(() async {
    final importedDeckNames = <String>[];
    var importedCards = 0;
    for (final root in preview.tree) {
      var rootName = root.name.trim();
      if (rootName.isEmpty) rootName = options.deckNameIfMissing.trim();
      if (rootName.isEmpty) {
        throw const FormatException('Name your deck before importing.');
      }

      final rootDecks = await (_database.select(
        _database.decks,
      )..where((deck) => deck.parentId.isNull())).get();
      final matchingRoot = _findNamedDeck(rootDecks, rootName);
      switch (options.sameNameDecision) {
        case SameNameDecision.merge:
          if (matchingRoot != null) {
            rootName = matchingRoot.name;
          }
        case SameNameDecision.replace:
          if (matchingRoot != null) await _deleteDeckSubtree(matchingRoot.id);
        case SameNameDecision.copy:
          if (matchingRoot != null) {
            rootName = await _nextCopyName(rootName);
          }
      }

      final rootDeck = await _findOrCreateDeck(
        rootName,
        parentId: null,
        parentPath: null,
        reuseExisting: options.sameNameDecision == SameNameDecision.merge,
      );
      importedDeckNames.add(rootDeck.name);
      importedCards += await _importNodeCardsAndChildren(
        root,
        rootDeck,
        reuseExistingChildren:
            options.sameNameDecision == SameNameDecision.merge,
        skipBad: options.skipBad,
        sameNameDecision: options.sameNameDecision,
      );
    }
    return ImportCommitResult(
      importedCards: importedCards,
      deckNames: List.unmodifiable(importedDeckNames),
    );
  });

  Future<int> _importNodeCardsAndChildren(
    ParsedDeckNode node,
    _DeckDestination destination, {
    required bool reuseExistingChildren,
    required bool skipBad,
    required SameNameDecision sameNameDecision,
  }) async {
    final hashes = await existingQuestionHashes(destination.path);
    var inserted = 0;
    for (final card in node.cards) {
      if (card.status == ParsedCardStatus.duplicate) {
        final duplicateOnlyInDatabase =
            card.issues.contains(duplicateInDatabaseIssue) &&
            !card.issues.contains(duplicateInFileIssue);
        final decisionAllowsExisting =
            sameNameDecision != SameNameDecision.merge;
        if (!duplicateOnlyInDatabase || !decisionAllowsExisting) continue;
      }
      if (card.status == ParsedCardStatus.bad) {
        if (skipBad) continue;
        throw const FormatException(
          'Fix or delete all bad cards before importing, or enable skipping bad cards.',
        );
      }
      final hash = normalizeImportQuestion(card.question);
      if (!hashes.add(hash)) continue;
      final noteId = _uuid.v4();
      final now = DateTime.now();
      await _database
          .into(_database.notes)
          .insert(
            NotesCompanion.insert(
              id: noteId,
              deckId: destination.id,
              question: card.question,
              answer: card.answer,
              hint: Value(card.hint),
              source: Value(card.source),
              tags: jsonEncode(card.tags),
              reversed: Value(card.reversed),
              createdAt: now,
              updatedAt: now,
              contentHash: hash,
            ),
          );
      await _insertCard(noteId, 'forward', now);
      if (card.reversed) await _insertCard(noteId, 'reverse', now);
      inserted++;
    }

    for (final child in node.children) {
      final childDeck = await _findOrCreateDeck(
        child.name,
        parentId: destination.id,
        parentPath: destination.path,
        reuseExisting: reuseExistingChildren,
      );
      inserted += await _importNodeCardsAndChildren(
        child,
        childDeck,
        reuseExistingChildren: reuseExistingChildren,
        skipBad: skipBad,
        sameNameDecision: sameNameDecision,
      );
    }
    return inserted;
  }

  Future<void> _insertCard(
    String noteId,
    String direction,
    DateTime now,
  ) async {
    await _database
        .into(_database.cards)
        .insert(
          CardsCompanion.insert(
            id: _uuid.v4(),
            noteId: noteId,
            direction: direction,
            state: 'new',
            due: now,
          ),
        );
  }

  Future<_DeckDestination> _findOrCreateDeck(
    String name, {
    required String? parentId,
    required String? parentPath,
    required bool reuseExisting,
  }) async {
    if (name.trim().isEmpty) {
      throw const FormatException('Deck headings cannot be empty.');
    }
    if (reuseExisting) {
      final siblings =
          await (_database.select(_database.decks)..where(
                (deck) => parentId == null
                    ? deck.parentId.isNull()
                    : deck.parentId.equals(parentId),
              ))
              .get();
      final existing = _findNamedDeck(siblings, name);
      if (existing != null) {
        return _DeckDestination(existing.id, existing.name, existing.path);
      }
    }
    final path = parentPath == null ? name : '$parentPath::$name';
    final id = _uuid.v4();
    await _database
        .into(_database.decks)
        .insert(
          DecksCompanion.insert(
            id: id,
            parentId: Value(parentId),
            name: name,
            path: path,
            createdAt: DateTime.now(),
          ),
        );
    return _DeckDestination(id, name, path);
  }

  DeckRow? _findNamedDeck(Iterable<DeckRow> decks, String name) {
    final normalizedName = name.trim().toLowerCase();
    for (final deck in decks) {
      if (deck.name.trim().toLowerCase() == normalizedName) return deck;
    }
    return null;
  }

  Future<String> _nextCopyName(String baseName) async {
    final roots = await (_database.select(
      _database.decks,
    )..where((deck) => deck.parentId.isNull())).get();
    final names = roots.map((deck) => deck.name.toLowerCase()).toSet();
    var suffix = 2;
    while (names.contains('$baseName ($suffix)'.toLowerCase())) {
      suffix++;
    }
    return '$baseName ($suffix)';
  }

  Future<void> _deleteDeckSubtree(String rootId) async {
    final allDecks = await _database.select(_database.decks).get();
    final descendantsByParent = <String?, List<DeckRow>>{};
    for (final deck in allDecks) {
      descendantsByParent.putIfAbsent(deck.parentId, () => []).add(deck);
    }
    final subtree = <DeckRow>[];
    final pending = <String>[rootId];
    while (pending.isNotEmpty) {
      final id = pending.removeLast();
      final deck = allDecks
          .where((candidate) => candidate.id == id)
          .firstOrNull;
      if (deck == null) continue;
      subtree.add(deck);
      pending.addAll(
        descendantsByParent[id]?.map((child) => child.id) ?? const <String>[],
      );
    }
    final deckIds = subtree.map((deck) => deck.id).toSet();
    final settingsIds = subtree
        .map((deck) => deck.settingsId)
        .whereType<String>()
        .toSet();
    final noteRows = await (_database.select(
      _database.notes,
    )..where((note) => note.deckId.isIn(deckIds))).get();
    final noteIds = noteRows.map((note) => note.id).toList(growable: false);
    final cardRows = noteIds.isEmpty
        ? <CardRow>[]
        : await (_database.select(
            _database.cards,
          )..where((card) => card.noteId.isIn(noteIds))).get();
    final cardIds = cardRows.map((card) => card.id).toList(growable: false);

    for (final chunk in _chunks(cardIds)) {
      await (_database.delete(
        _database.reviewLogs,
      )..where((log) => log.cardId.isIn(chunk))).go();
      await (_database.delete(
        _database.cards,
      )..where((card) => card.id.isIn(chunk))).go();
    }
    for (final chunk in _chunks(noteIds)) {
      await (_database.delete(
        _database.notes,
      )..where((note) => note.id.isIn(chunk))).go();
    }
    for (final chunk in _chunks(deckIds.toList(growable: false))) {
      await (_database.delete(
        _database.decks,
      )..where((deck) => deck.id.isIn(chunk))).go();
    }
    if (settingsIds.isNotEmpty) {
      final otherDecks = await (_database.select(
        _database.decks,
      )..where((deck) => deck.settingsId.isIn(settingsIds))).get();
      final unsharedSettings = settingsIds
          .where((id) => !otherDecks.any((deck) => deck.settingsId == id))
          .toSet();
      if (unsharedSettings.isNotEmpty) {
        await (_database.delete(
          _database.deckSettingsTable,
        )..where((settings) => settings.id.isIn(unsharedSettings))).go();
      }
    }
  }

  Iterable<List<T>> _chunks<T>(List<T> values, {int size = 500}) sync* {
    for (var start = 0; start < values.length; start += size) {
      final end = (start + size < values.length) ? start + size : values.length;
      yield values.sublist(start, end);
    }
  }
}

class _DeckDestination {
  const _DeckDestination(this.id, this.name, this.path);

  final String id;
  final String name;
  final String path;
}
