import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/auth/data/firebase_auth_gateway.dart';
import 'package:rattha/features/auth/data/firebase_auth_repository.dart';
import 'package:rattha/features/auth/data/firestore_profile_gateway.dart';
import 'package:rattha/features/auth/data/profanity_word_list.dart';
import 'package:rattha/features/auth/data/unavailable_auth_repository.dart';
import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/auth_repository.dart';
import 'package:rattha/features/auth/domain/profanity_filter.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

/// True once `Firebase.initializeApp` succeeded in `main.dart`.
///
/// Defaults to false so widget tests and unmocked builds stay guest-only.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

/// Feature composition root: presentation only ever sees [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const UnavailableAuthRepository();
  }
  return FirebaseAuthRepository(
    FirebaseAuthGateway(),
    FirestoreProfileGateway(),
  );
});

/// Signed-in identity stream. Emits `null` for guests.
final authStateProvider = StreamProvider<AuthAccount?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Convenience snapshot of [authStateProvider].
final currentAuthAccountProvider = Provider<AuthAccount?>((ref) {
  return ref.watch(authStateProvider).value;
});

/// Live public profile for the signed-in user; `null` for guests or while the
/// profile document is still being created.
final currentProfileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentAuthAccountProvider)?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(authRepositoryProvider).watchProfile(uid);
});

/// Bundled profanity list used by Create Profile.
final profanityFilterProvider = FutureProvider<ProfanityFilter>((ref) {
  return ProfanityWordList.load();
});
