import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/constants/local_storage_keys.dart';
import 'package:rattha/core/database/app_database.dart';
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
}
