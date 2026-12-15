import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/gamification/domain/badges.dart';
import 'package:rattha/features/profile/data/drift_profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase database;
  late DriftProfileRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftProfileRepository(database);
  });

  tearDown(() => database.close());

  test('loads an empty local profile and initializes its join date', () async {
    final profile = await repository.loadOverview();

    expect(profile.isGuest, isTrue);
    expect(profile.totalXp, 0);
    expect(profile.level, 1);
    expect(profile.currentStreak, 0);
    expect(profile.cardsReviewed, 0);
    expect(profile.totalCards, 0);
    expect(profile.showcaseBadgeIds, isEmpty);

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(LocalStorageKeys.profileFirstLaunchDate),
      isNotNull,
    );
  });

  test('does not save showcase badges that were not earned', () async {
    await repository.saveShowcaseBadgeIds(['streak:gold']);

    final profile = await repository.loadOverview();

    expect(profile.showcaseBadgeIds, isEmpty);
  });

  test('badge gallery reads the v2 table with correct progress', () async {
    final now = DateTime(2026, 12, 12, 12);
    await database
        .into(database.decks)
        .insert(
          DecksCompanion.insert(
            id: 'deck-1',
            name: 'Deck',
            path: 'Deck',
            createdAt: now,
          ),
        );
    await database
        .into(database.notes)
        .insert(
          NotesCompanion.insert(
            id: 'note-1',
            deckId: 'deck-1',
            question: 'Q',
            answer: 'A',
            tags: '[]',
            createdAt: now,
            updatedAt: now,
            contentHash: 'hash',
          ),
        );
    await database
        .into(database.cards)
        .insert(
          CardsCompanion.insert(
            id: 'card-1',
            noteId: 'note-1',
            direction: 'forward',
            state: 'new',
            due: now,
          ),
        );
    await database.batch((batch) {
      batch.insertAll(database.reviewLogs, [
        for (var index = 0; index < 112; index++)
          ReviewLogsCompanion.insert(
            id: 'review-$index',
            cardId: 'card-1',
            rating: 2,
            reviewedAt: now.subtract(Duration(minutes: index)),
            durationMs: 1000,
            prevState: '{}',
            xpGained: 0,
          ),
      ]);
    });

    final badges = await repository.loadBadges();

    expect(badges, hasLength(BadgeFamily.values.length));
    expect(
      badges.map((badge) => badge.familyId),
      BadgeFamily.values.map((family) => family.name),
    );
    final reviewed = badges.singleWhere(
      (badge) => badge.familyId == 'cardsReviewed',
    );
    expect(reviewed.value, 112);
    expect(reviewed.nextTier, 'bronze');
    expect(reviewed.nextThreshold, 500);
    expect(reviewed.progressFrom, 0);
  });
}
