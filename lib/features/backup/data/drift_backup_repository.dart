import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/backup/domain/backup_use_cases.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';

/// Drift archive implementation. Settings are written after the database
/// transaction; if that write fails, the previous database archive is restored.
class DriftBackupRepository implements BackupRepository {
  const DriftBackupRepository(this._database, this._settings);

  static const format = 'rattha-backup';
  static const version = 1;

  final AppDatabase _database;
  final SettingsPreferencesRepository _settings;

  @override
  Future<String> exportBackup({DateTime? exportedAt}) async {
    final settings = await _settings.readSnapshot();
    final archive = <String, Object?>{
      'format': format,
      'version': version,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'settings': settings.toBackupJson(),
      'deckSettings': [
        for (final row
            in await _database.select(_database.deckSettingsTable).get())
          {
            'id': row.id,
            'newPerDay': row.newPerDay,
            'maxReviewsPerDay': row.maxReviewsPerDay,
            'shuffleNew': row.shuffleNew,
            'shuffleReviews': row.shuffleReviews,
            'targetRetention': row.targetRetention,
          },
      ],
      'decks': [
        for (final row in await _database.select(_database.decks).get())
          {
            'id': row.id,
            'parentId': row.parentId,
            'name': row.name,
            'path': row.path,
            'createdAt': row.createdAt.toIso8601String(),
            'settingsId': row.settingsId,
          },
      ],
      'notes': [
        for (final row in await _database.select(_database.notes).get())
          {
            'id': row.id,
            'deckId': row.deckId,
            'question': row.question,
            'answer': row.answer,
            'hint': row.hint,
            'source': row.source,
            'tags': row.tags,
            'reversed': row.reversed,
            'createdAt': row.createdAt.toIso8601String(),
            'updatedAt': row.updatedAt.toIso8601String(),
            'contentHash': row.contentHash,
          },
      ],
      'cards': [
        for (final row in await _database.select(_database.cards).get())
          {
            'id': row.id,
            'noteId': row.noteId,
            'direction': row.direction,
            'state': row.state,
            'due': row.due.toIso8601String(),
            'stability': row.stability,
            'difficulty': row.difficulty,
            'lastReview': row.lastReview?.toIso8601String(),
            'reps': row.reps,
            'lapses': row.lapses,
            'suspended': row.suspended,
            'learningStep': row.learningStep,
          },
      ],
      'reviewLogs': [
        for (final row in await _database.select(_database.reviewLogs).get())
          {
            'id': row.id,
            'cardId': row.cardId,
            'rating': row.rating,
            'reviewedAt': row.reviewedAt.toIso8601String(),
            'durationMs': row.durationMs,
            'prevState': row.prevState,
            'xpGained': row.xpGained,
          },
      ],
      'xpEvents': [
        for (final row in await _database.select(_database.xpEvents).get())
          {
            'id': row.id,
            'amount': row.amount,
            'reason': row.reason,
            'createdAt': row.createdAt.toIso8601String(),
          },
      ],
      'dailyStats': [
        for (final row in await _database.select(_database.dailyStats).get())
          {
            'date': row.date,
            'reviews': row.reviews,
            'correct': row.correct,
            'timeMs': row.timeMs,
            'goalHit': row.goalHit,
          },
      ],
      'badgesEarned': [
        for (final row in await _database.select(_database.badgesEarned).get())
          {
            'id': row.id,
            'badgeId': row.badgeId,
            'tier': row.tier,
            'earnedAt': row.earnedAt.toIso8601String(),
          },
      ],
      'streakState': [
        for (final row in await _database.select(_database.streakState).get())
          {
            'id': row.id,
            'currentStreak': row.currentStreak,
            'bestStreak': row.bestStreak,
            'lastReviewDate': row.lastReviewDate,
            'freezes': row.freezes,
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(archive);
  }

  @override
  Future<void> restoreBackup(String contents) async {
    final archive = _parseArchive(contents);
    final previousContents = await exportBackup();
    final previous = _parseArchive(previousContents);
    final previousSettings = await _settings.readSnapshot();

    await _replaceDatabase(archive);
    try {
      await _settings.writeSnapshot(archive.settings);
    } catch (_) {
      await _replaceDatabase(previous);
      await _settings.writeSnapshot(previousSettings);
      rethrow;
    }
  }

  Future<void> _replaceDatabase(_BackupArchive archive) {
    return _database.transaction(() async {
      await _database.delete(_database.reviewLogs).go();
      await _database.delete(_database.cards).go();
      await _database.delete(_database.notes).go();
      await _database.delete(_database.decks).go();
      await _database.delete(_database.deckSettingsTable).go();
      await _database.delete(_database.xpEvents).go();
      await _database.delete(_database.dailyStats).go();
      await _database.delete(_database.badgesEarned).go();
      await _database.delete(_database.streakState).go();

      for (final row in archive.deckSettings) {
        await _database
            .into(_database.deckSettingsTable)
            .insert(
              DeckSettingsTableCompanion.insert(
                id: _string(row, 'id'),
                newPerDay: Value(_nullableInt(row, 'newPerDay')),
                maxReviewsPerDay: Value(_nullableInt(row, 'maxReviewsPerDay')),
                shuffleNew: Value(_nullableBool(row, 'shuffleNew')),
                shuffleReviews: Value(_nullableBool(row, 'shuffleReviews')),
                targetRetention: Value(_nullableDouble(row, 'targetRetention')),
              ),
            );
      }
      for (final row in _topologicalDecks(archive.decks)) {
        await _database
            .into(_database.decks)
            .insert(
              DecksCompanion.insert(
                id: _string(row, 'id'),
                parentId: Value(_nullableString(row, 'parentId')),
                name: _string(row, 'name'),
                path: _string(row, 'path'),
                createdAt: _date(row, 'createdAt'),
                settingsId: Value(_nullableString(row, 'settingsId')),
              ),
            );
      }
      for (final row in archive.notes) {
        await _database
            .into(_database.notes)
            .insert(
              NotesCompanion.insert(
                id: _string(row, 'id'),
                deckId: _string(row, 'deckId'),
                question: _string(row, 'question'),
                answer: _string(row, 'answer'),
                hint: Value(_nullableString(row, 'hint')),
                source: Value(_nullableString(row, 'source')),
                tags: _string(row, 'tags'),
                reversed: Value(_bool(row, 'reversed')),
                createdAt: _date(row, 'createdAt'),
                updatedAt: _date(row, 'updatedAt'),
                contentHash: _string(row, 'contentHash'),
              ),
            );
      }
      for (final row in archive.cards) {
        await _database
            .into(_database.cards)
            .insert(
              CardsCompanion.insert(
                id: _string(row, 'id'),
                noteId: _string(row, 'noteId'),
                direction: _string(row, 'direction'),
                state: _string(row, 'state'),
                due: _date(row, 'due'),
                stability: Value(_nullableDouble(row, 'stability')),
                difficulty: Value(_nullableDouble(row, 'difficulty')),
                lastReview: Value(_nullableDate(row, 'lastReview')),
                reps: Value(_int(row, 'reps')),
                lapses: Value(_int(row, 'lapses')),
                suspended: Value(_bool(row, 'suspended')),
                learningStep: Value(_int(row, 'learningStep')),
              ),
            );
      }
      for (final row in archive.reviewLogs) {
        await _database
            .into(_database.reviewLogs)
            .insert(
              ReviewLogsCompanion.insert(
                id: _string(row, 'id'),
                cardId: _string(row, 'cardId'),
                rating: _int(row, 'rating'),
                reviewedAt: _date(row, 'reviewedAt'),
                durationMs: _int(row, 'durationMs'),
                prevState: _string(row, 'prevState'),
                xpGained: _int(row, 'xpGained'),
              ),
            );
      }
      for (final row in archive.xpEvents) {
        await _database
            .into(_database.xpEvents)
            .insert(
              XpEventsCompanion.insert(
                id: _string(row, 'id'),
                amount: _int(row, 'amount'),
                reason: _string(row, 'reason'),
                createdAt: _date(row, 'createdAt'),
              ),
            );
      }
      for (final row in archive.dailyStats) {
        await _database
            .into(_database.dailyStats)
            .insert(
              DailyStatsCompanion.insert(
                date: _string(row, 'date'),
                reviews: Value(_int(row, 'reviews')),
                correct: Value(_int(row, 'correct')),
                timeMs: Value(_int(row, 'timeMs')),
                goalHit: Value(_bool(row, 'goalHit')),
              ),
            );
      }
      for (final row in archive.badgesEarned) {
        await _database
            .into(_database.badgesEarned)
            .insert(
              BadgesEarnedCompanion.insert(
                id: _string(row, 'id'),
                badgeId: _string(row, 'badgeId'),
                tier: _string(row, 'tier'),
                earnedAt: _date(row, 'earnedAt'),
              ),
            );
      }
      for (final row in archive.streakState) {
        await _database
            .into(_database.streakState)
            .insert(
              StreakStateCompanion.insert(
                id: _string(row, 'id'),
                currentStreak: Value(_int(row, 'currentStreak')),
                bestStreak: Value(_int(row, 'bestStreak')),
                lastReviewDate: Value(_nullableString(row, 'lastReviewDate')),
                freezes: Value(_int(row, 'freezes')),
              ),
            );
      }
    });
  }
}

class _BackupArchive {
  const _BackupArchive({
    required this.settings,
    required this.deckSettings,
    required this.decks,
    required this.notes,
    required this.cards,
    required this.reviewLogs,
    required this.xpEvents,
    required this.dailyStats,
    required this.badgesEarned,
    required this.streakState,
  });

  final SettingsSnapshot settings;
  final List<Map<String, dynamic>> deckSettings;
  final List<Map<String, dynamic>> decks;
  final List<Map<String, dynamic>> notes;
  final List<Map<String, dynamic>> cards;
  final List<Map<String, dynamic>> reviewLogs;
  final List<Map<String, dynamic>> xpEvents;
  final List<Map<String, dynamic>> dailyStats;
  final List<Map<String, dynamic>> badgesEarned;
  final List<Map<String, dynamic>> streakState;
}

_BackupArchive _parseArchive(String contents) {
  final decoded = jsonDecode(contents);
  if (decoded is! Map<String, dynamic> ||
      decoded['format'] != DriftBackupRepository.format ||
      decoded['version'] != DriftBackupRepository.version) {
    throw const FormatException('Unsupported Rattha backup format or version.');
  }
  try {
    final archive = _BackupArchive(
      settings: SettingsSnapshot.fromBackupJson(decoded['settings']),
      deckSettings: _rows(decoded['deckSettings'], const [
        'id',
        'newPerDay',
        'maxReviewsPerDay',
        'shuffleNew',
        'shuffleReviews',
        'targetRetention',
      ]),
      decks: _rows(decoded['decks'], const [
        'id',
        'parentId',
        'name',
        'path',
        'createdAt',
        'settingsId',
      ]),
      notes: _rows(decoded['notes'], const [
        'id',
        'deckId',
        'question',
        'answer',
        'hint',
        'source',
        'tags',
        'reversed',
        'createdAt',
        'updatedAt',
        'contentHash',
      ]),
      cards: _rows(decoded['cards'], const [
        'id',
        'noteId',
        'direction',
        'state',
        'due',
        'stability',
        'difficulty',
        'lastReview',
        'reps',
        'lapses',
        'suspended',
        'learningStep',
      ]),
      reviewLogs: _rows(decoded['reviewLogs'], const [
        'id',
        'cardId',
        'rating',
        'reviewedAt',
        'durationMs',
        'prevState',
        'xpGained',
      ]),
      xpEvents: _rows(decoded['xpEvents'], const [
        'id',
        'amount',
        'reason',
        'createdAt',
      ]),
      dailyStats: _rows(decoded['dailyStats'], const [
        'date',
        'reviews',
        'correct',
        'timeMs',
        'goalHit',
      ]),
      badgesEarned: _rows(decoded['badgesEarned'], const [
        'id',
        'badgeId',
        'tier',
        'earnedAt',
      ]),
      streakState: _rows(decoded['streakState'], const [
        'id',
        'currentStreak',
        'bestStreak',
        'lastReviewDate',
        'freezes',
      ]),
    );
    _validateArchive(archive);
    return archive;
  } on FormatException {
    rethrow;
  } catch (error) {
    throw FormatException('Invalid Rattha backup: $error');
  }
}

List<Map<String, dynamic>> _rows(Object? value, List<String> requiredKeys) {
  if (value is! List) throw const FormatException('Expected an array.');
  return [
    for (final item in value)
      if (item is Map<String, dynamic> && requiredKeys.every(item.containsKey))
        item
      else
        throw const FormatException('Backup row is incomplete.'),
  ];
}

void _validateArchive(_BackupArchive archive) {
  final deckSettings = _uniqueIds(archive.deckSettings, 'id');
  final decks = _uniqueIds(archive.decks, 'id');
  final notes = _uniqueIds(archive.notes, 'id');
  final cards = _uniqueIds(archive.cards, 'id');
  _uniqueIds(archive.reviewLogs, 'id');
  _uniqueIds(archive.xpEvents, 'id');
  _uniqueIds(archive.badgesEarned, 'id');
  _uniqueIds(archive.streakState, 'id');
  _uniqueIds(archive.dailyStats, 'date');
  for (final row in archive.decks) {
    final parent = _nullableString(row, 'parentId');
    final settings = _nullableString(row, 'settingsId');
    if (parent != null && !decks.contains(parent) ||
        settings != null && !deckSettings.contains(settings)) {
      throw const FormatException('Backup contains a broken deck reference.');
    }
    _string(row, 'name');
    _string(row, 'path');
    _date(row, 'createdAt');
  }
  for (final row in archive.notes) {
    if (!decks.contains(_string(row, 'deckId'))) {
      throw const FormatException('Backup contains a broken note reference.');
    }
    for (final key in ['question', 'answer', 'tags', 'contentHash']) {
      _string(row, key);
    }
    _nullableString(row, 'hint');
    _nullableString(row, 'source');
    _bool(row, 'reversed');
    _date(row, 'createdAt');
    _date(row, 'updatedAt');
  }
  for (final row in archive.cards) {
    if (!notes.contains(_string(row, 'noteId'))) {
      throw const FormatException('Backup contains a broken card reference.');
    }
    for (final key in ['direction', 'state']) {
      _string(row, key);
    }
    _date(row, 'due');
    _nullableDouble(row, 'stability');
    _nullableDouble(row, 'difficulty');
    _nullableDate(row, 'lastReview');
    _int(row, 'reps');
    _int(row, 'lapses');
    _bool(row, 'suspended');
    _int(row, 'learningStep');
  }
  for (final row in archive.reviewLogs) {
    if (!cards.contains(_string(row, 'cardId'))) {
      throw const FormatException('Backup contains a broken review reference.');
    }
    _int(row, 'rating');
    _date(row, 'reviewedAt');
    _int(row, 'durationMs');
    _string(row, 'prevState');
    _int(row, 'xpGained');
  }
  for (final row in archive.deckSettings) {
    _string(row, 'id');
    _nullableInt(row, 'newPerDay');
    _nullableInt(row, 'maxReviewsPerDay');
    _nullableBool(row, 'shuffleNew');
    _nullableBool(row, 'shuffleReviews');
    _nullableDouble(row, 'targetRetention');
  }
  for (final row in archive.xpEvents) {
    _int(row, 'amount');
    _string(row, 'reason');
    _date(row, 'createdAt');
  }
  for (final row in archive.dailyStats) {
    _string(row, 'date');
    _int(row, 'reviews');
    _int(row, 'correct');
    _int(row, 'timeMs');
    _bool(row, 'goalHit');
  }
  for (final row in archive.badgesEarned) {
    _string(row, 'badgeId');
    _string(row, 'tier');
    _date(row, 'earnedAt');
  }
  for (final row in archive.streakState) {
    _int(row, 'currentStreak');
    _int(row, 'bestStreak');
    _nullableString(row, 'lastReviewDate');
    _int(row, 'freezes');
  }
  _topologicalDecks(archive.decks);
}

Set<String> _uniqueIds(List<Map<String, dynamic>> rows, String key) {
  final ids = <String>{};
  for (final row in rows) {
    if (!ids.add(_string(row, key))) {
      throw FormatException('Duplicate $key in backup.');
    }
  }
  return ids;
}

List<Map<String, dynamic>> _topologicalDecks(List<Map<String, dynamic>> decks) {
  final pending = [...decks];
  final inserted = <String>{};
  final ordered = <Map<String, dynamic>>[];
  while (pending.isNotEmpty) {
    final ready = pending.where((row) {
      final parent = _nullableString(row, 'parentId');
      return parent == null || inserted.contains(parent);
    }).toList();
    if (ready.isEmpty) {
      throw const FormatException('Deck tree contains a cycle.');
    }
    for (final row in ready) {
      pending.remove(row);
      inserted.add(_string(row, 'id'));
      ordered.add(row);
    }
  }
  return ordered;
}

String _string(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is! String) {
    throw FormatException('Backup field $key must be text.');
  }
  return value;
}

String? _nullableString(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value == null || value is String) return value as String?;
  throw FormatException('Backup field $key must be text or null.');
}

int _int(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is! int) {
    throw FormatException('Backup field $key must be an integer.');
  }
  return value;
}

int? _nullableInt(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value == null || value is int) return value as int?;
  throw FormatException('Backup field $key must be an integer or null.');
}

bool _bool(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is! bool) {
    throw FormatException('Backup field $key must be boolean.');
  }
  return value;
}

bool? _nullableBool(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value == null || value is bool) return value as bool?;
  throw FormatException('Backup field $key must be boolean or null.');
}

double? _nullableDouble(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value == null) return null;
  if (value is num && value.toDouble().isFinite) return value.toDouble();
  throw FormatException('Backup field $key must be numeric or null.');
}

DateTime _date(Map<String, dynamic> row, String key) {
  final value = _string(row, key);
  try {
    return DateTime.parse(value);
  } on FormatException {
    throw FormatException('Backup field $key is not a valid date.');
  }
}

DateTime? _nullableDate(Map<String, dynamic> row, String key) {
  final value = _nullableString(row, key);
  if (value == null) return null;
  try {
    return DateTime.parse(value);
  } on FormatException {
    throw FormatException('Backup field $key is not a valid date.');
  }
}
