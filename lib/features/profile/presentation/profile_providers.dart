import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/gamification/gamification_providers.dart';
import 'package:rattha/features/profile/data/drift_profile_repository.dart';
import 'package:rattha/features/profile/data/firestore_public_profile_repository.dart';
import 'package:rattha/features/profile/domain/profile_stats.dart';
import 'package:rattha/features/profile/domain/public_profile.dart';

/// Feature composition root: presentation watches the domain contract only.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return DriftProfileRepository(ref.watch(appDatabaseProvider));
});

/// Public profile writes for Edit Profile (screen 24).
final publicProfileRepositoryProvider = Provider<PublicProfileRepository>((
  ref,
) {
  return FirestorePublicProfileRepository();
});

final profileOverviewProvider = FutureProvider<ProfileOverview>((ref) async {
  ref.watch(gamificationRevisionProvider);
  final account = ref.watch(currentAuthAccountProvider);
  final remote = ref.watch(currentProfileProvider).value;
  final local = await ref.watch(profileRepositoryProvider).loadOverview();
  if (account == null) {
    return local.copyWith(isGuest: true);
  }
  // Signed-in users see the public profile name/avatar; stats stay local.
  return local.copyWith(
    isGuest: false,
    displayName: remote?.username,
    avatarId: remote?.avatarId ?? 'owl',
  );
});

final profileStatsProvider = FutureProvider<ProfileStatsSnapshot>((ref) {
  ref.watch(gamificationRevisionProvider);
  return ref.watch(profileRepositoryProvider).loadStats();
});

final profileBadgesProvider = FutureProvider<List<BadgeProgress>>((ref) {
  ref.watch(gamificationRevisionProvider);
  return ref.watch(profileRepositoryProvider).loadBadges();
});
