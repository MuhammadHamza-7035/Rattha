import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/backup/data/drift_backup_repository.dart';
import 'package:rattha/features/backup/domain/backup_use_cases.dart';
import 'package:rattha/features/decks/data/decks_local_repository.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/study/data/study_repository_impl.dart';
import 'package:rattha/features/study/domain/scheduler.dart';
import 'package:rattha/features/study/domain/study_repository.dart';
import 'package:rattha/features/study/domain/usecases/study_use_cases.dart';
import 'package:rattha/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final deckRepositoryProvider = Provider<DeckRepository>((ref) {
  return DriftDeckRepository(ref.watch(appDatabaseProvider));
});

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return DriftCardRepository(ref.watch(appDatabaseProvider));
});

final studyRepositoryProvider = Provider<StudyRepository>((ref) {
  return DriftStudyRepository(ref.watch(appDatabaseProvider));
});

final studySchedulerProvider = Provider<Scheduler>(
  (ref) => const FsrsScheduler(),
);

final buildStudyQueueProvider = Provider<BuildStudyQueue>((ref) {
  return BuildStudyQueue(ref.watch(studyRepositoryProvider));
});

final buildQuickQueueProvider = Provider<BuildQuickQueue>((ref) {
  return BuildQuickQueue(ref.watch(studyRepositoryProvider));
});

final answerCardProvider = Provider<AnswerCard>((ref) {
  return AnswerCard(
    ref.watch(studyRepositoryProvider),
    ref.watch(studySchedulerProvider),
  );
});

final undoLastAnswerProvider = Provider<UndoLastAnswer>((ref) {
  return UndoLastAnswer(ref.watch(studyRepositoryProvider));
});

final getNextDueTimeProvider = Provider<GetNextDueTime>((ref) {
  return GetNextDueTime(ref.watch(studyRepositoryProvider));
});

final suspendCardProvider = Provider<SuspendCard>((ref) {
  return SuspendCard(ref.watch(studyRepositoryProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return const SharedPreferencesSettingsRepository();
});

final settingsPreferencesRepositoryProvider =
    Provider<SettingsPreferencesRepository>((ref) {
      return const SharedPreferencesSettingsRepository();
    });

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return DriftBackupRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(settingsPreferencesRepositoryProvider),
  );
});

final exportBackupProvider = Provider<ExportBackup>((ref) {
  return ExportBackup(ref.watch(backupRepositoryProvider));
});

final restoreBackupProvider = Provider<RestoreBackup>((ref) {
  return RestoreBackup(ref.watch(backupRepositoryProvider));
});
