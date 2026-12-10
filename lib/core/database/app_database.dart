import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('DeckRow')
class Decks extends Table {
  TextColumn get id => text()();
  TextColumn get parentId =>
      text().nullable().references(Decks, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get path => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get settingsId => text().nullable().references(
    DeckSettingsTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DeckSettingsTable extends Table {
  @override
  String get tableName => 'deck_settings';

  TextColumn get id => text()();
  IntColumn get newPerDay => integer().nullable()();
  IntColumn get maxReviewsPerDay => integer().nullable()();
  BoolColumn get shuffleNew => boolean().nullable()();
  BoolColumn get shuffleReviews => boolean().nullable()();
  RealColumn get targetRetention => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@TableIndex(name: 'notes_deck_id_idx', columns: {#deckId})
@TableIndex(name: 'notes_content_hash_idx', columns: {#contentHash})
@DataClassName('NoteRow')
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get deckId =>
      text().references(Decks, #id, onDelete: KeyAction.cascade)();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  TextColumn get hint => text().nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get tags => text()();
  BoolColumn get reversed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get contentHash => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@TableIndex(name: 'cards_due_idx', columns: {#due})
@TableIndex(name: 'cards_note_id_idx', columns: {#noteId})
@DataClassName('CardRow')
class Cards extends Table {
  TextColumn get id => text()();
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get direction => text()();
  TextColumn get state => text()();
  DateTimeColumn get due => dateTime()();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  DateTimeColumn get lastReview => dateTime().nullable()();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  BoolColumn get suspended => boolean().withDefault(const Constant(false))();
  IntColumn get learningStep => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get cardId =>
      text().references(Cards, #id, onDelete: KeyAction.cascade)();
  IntColumn get rating => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  IntColumn get durationMs => integer()();
  TextColumn get prevState => text()();
  IntColumn get xpGained => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class XpEvents extends Table {
  TextColumn get id => text()();
  IntColumn get amount => integer()();
  TextColumn get reason => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DailyStats extends Table {
  TextColumn get date => text()();
  IntColumn get reviews => integer().withDefault(const Constant(0))();
  IntColumn get correct => integer().withDefault(const Constant(0))();
  IntColumn get timeMs => integer().withDefault(const Constant(0))();
  BoolColumn get goalHit => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

class BadgesEarned extends Table {
  TextColumn get id => text()();
  TextColumn get badgeId => text()();
  TextColumn get tier => text()();
  DateTimeColumn get earnedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StreakState extends Table {
  TextColumn get id => text()();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get bestStreak => integer().withDefault(const Constant(0))();
  TextColumn get lastReviewDate => text().nullable()();
  IntColumn get freezes => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Decks,
    DeckSettingsTable,
    Notes,
    Cards,
    ReviewLogs,
    XpEvents,
    DailyStats,
    BadgesEarned,
    StreakState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Deliberately empty for schema version 1; add versioned migrations here.
    },
  );
}

QueryExecutor _openConnection() => driftDatabase(name: 'rattha');
