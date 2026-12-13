import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/backup/data/drift_backup_repository.dart';
import 'package:rattha/features/backup/domain/backup_use_cases.dart';
import 'package:rattha/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;
  late SharedPreferencesSettingsRepository settings;
  late DriftBackupRepository repository;
  final exportedAt = DateTime.utc(2026, 12, 13, 12);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase(NativeDatabase.memory());
    settings = const SharedPreferencesSettingsRepository();
    repository = DriftBackupRepository(database, settings);
  });

  tearDown(() async => database.close());

  test(
    'round trips the deck tree, note, card state, logs and settings',
    () async {
      await _seed(database, settings);
      final export = ExportBackup(repository);
      final restore = RestoreBackup(repository);
      final contents = await export(exportedAt: exportedAt);
      final archive = jsonDecode(contents) as Map<String, dynamic>;
      expect(archive['format'], 'rattha-backup');
      expect(archive['version'], 1);

      await database.transaction(() async {
        await database.delete(database.reviewLogs).go();
        await database.delete(database.cards).go();
        await database.delete(database.notes).go();
        await database.delete(database.decks).go();
        await database.delete(database.deckSettingsTable).go();
        await database.delete(database.xpEvents).go();
        await database.delete(database.dailyStats).go();
        await database.delete(database.badgesEarned).go();
        await database.delete(database.streakState).go();
      });
      await settings.writeSnapshot(const SettingsSnapshot());

      await restore(contents);

      final restored = await export(exportedAt: exportedAt);
      expect(jsonDecode(restored), jsonDecode(contents));
      expect((await database.select(database.decks).get()), hasLength(2));
      expect(
        (await database.select(database.cards).get()).single.state,
        'review',
      );
      expect((await database.select(database.reviewLogs).get()), hasLength(1));
      expect(
        (await database.select(database.notes).get()).single.question,
        'Q',
      );
      expect(
        (await settings.readSnapshot()).toBackupJson(),
        const SettingsSnapshot(
          dailyGoal: 42,
          learningSteps: [Duration(minutes: 3), Duration(minutes: 12)],
          soundEnabled: true,
          hapticsEnabled: false,
          reminderTime: '06:30',
          remindersEnabled: true,
          appearance: 'sepia',
          cardTextSizeIndex: 2,
        ).toBackupJson(),
      );
    },
  );

  test(
    'corrupt and foreign backups are rejected without changing local data',
    () async {
      await _seed(database, settings);
      final contents = await repository.exportBackup(exportedAt: exportedAt);
      final before = jsonDecode(contents);
      final foreign = jsonDecode(contents) as Map<String, dynamic>
        ..['format'] = 'not-rattha';

      await expectLater(
        repository.restoreBackup('{broken'),
        throwsFormatException,
      );
      await expectLater(
        repository.restoreBackup(jsonEncode(foreign)),
        throwsFormatException,
      );
      expect(
        jsonDecode(await repository.exportBackup(exportedAt: exportedAt)),
        before,
      );
    },
  );
}

Future<void> _seed(
  AppDatabase database,
  SharedPreferencesSettingsRepository settings,
) async {
  final created = DateTime.utc(2026, 12, 1);
  final reviewed = DateTime.utc(2026, 12, 13, 10);
  await database
      .into(database.deckSettingsTable)
      .insert(
        DeckSettingsTableCompanion.insert(
          id: 'custom-settings',
          newPerDay: const Value(18),
          maxReviewsPerDay: const Value(150),
          shuffleNew: const Value(true),
          shuffleReviews: const Value(false),
          targetRetention: const Value(0.88),
        ),
      );
  await database
      .into(database.decks)
      .insert(
        DecksCompanion.insert(
          id: 'root',
          name: 'Root',
          path: 'Root',
          createdAt: created,
        ),
      );
  await database
      .into(database.decks)
      .insert(
        DecksCompanion.insert(
          id: 'child',
          parentId: const Value('root'),
          name: 'Child',
          path: 'Root::Child',
          createdAt: created,
          settingsId: const Value('custom-settings'),
        ),
      );
  await database
      .into(database.notes)
      .insert(
        NotesCompanion.insert(
          id: 'note',
          deckId: 'child',
          question: 'Q',
          answer: 'A',
          hint: const Value('H'),
          source: const Value('source'),
          tags: '["tag"]',
          reversed: const Value(true),
          createdAt: created,
          updatedAt: created,
          contentHash: 'hash',
        ),
      );
  await database
      .into(database.cards)
      .insert(
        CardsCompanion.insert(
          id: 'card',
          noteId: 'note',
          direction: 'reverse',
          state: 'review',
          due: reviewed,
          stability: const Value(12.5),
          difficulty: const Value(6.5),
          lastReview: Value(reviewed),
          reps: const Value(4),
          lapses: const Value(1),
          suspended: const Value(true),
          learningStep: const Value(2),
        ),
      );
  await database
      .into(database.reviewLogs)
      .insert(
        ReviewLogsCompanion.insert(
          id: 'log',
          cardId: 'card',
          rating: 2,
          reviewedAt: reviewed,
          durationMs: 1200,
          prevState: '{"state":"learning"}',
          xpGained: 7,
        ),
      );
  await database
      .into(database.xpEvents)
      .insert(
        XpEventsCompanion.insert(
          id: 'xp',
          amount: 7,
          reason: 'answer',
          createdAt: reviewed,
        ),
      );
  await database
      .into(database.dailyStats)
      .insert(
        DailyStatsCompanion.insert(
          date: '2026-12-13',
          reviews: const Value(1),
          correct: const Value(1),
          timeMs: const Value(1200),
          goalHit: const Value(false),
        ),
      );
  await database
      .into(database.badgesEarned)
      .insert(
        BadgesEarnedCompanion.insert(
          id: 'badge-row',
          badgeId: 'cards-reviewed',
          tier: 'bronze',
          earnedAt: reviewed,
        ),
      );
  await database
      .into(database.streakState)
      .insert(
        StreakStateCompanion.insert(
          id: 'default',
          currentStreak: const Value(3),
          bestStreak: const Value(5),
          lastReviewDate: const Value('2026-12-13'),
          freezes: const Value(1),
        ),
      );
  await settings.writeSnapshot(
    const SettingsSnapshot(
      dailyGoal: 42,
      learningSteps: [Duration(minutes: 3), Duration(minutes: 12)],
      soundEnabled: true,
      hapticsEnabled: false,
      reminderTime: '06:30',
      remindersEnabled: true,
      appearance: 'sepia',
      cardTextSizeIndex: 2,
    ),
  );
}
