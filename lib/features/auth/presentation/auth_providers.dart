import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/features/auth/domain/profanity_filter.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';
import 'package:rattha/features/gamification/gamification_providers.dart';

/// Local progress copied into `users/{uid}` on first profile creation.
typedef InitialProfileStats = ({
  int level,
  int totalXp,
  int currentStreak,
  int bestStreak,
  int cardsReviewed,
});

/// Reads the guest's local gamification totals.
///
/// Decks and review history never leave the device; only these counters are
/// copied into the public profile as a starting point.
final initialProfileStatsProvider = FutureProvider<InitialProfileStats>((
  ref,
) async {
  final summary = await ref
      .watch(gamificationSummaryRepositoryProvider)
      .getSummary();
  final snapshot = await ref.watch(gamificationRepositoryProvider).snapshot();
  return (
    level: summary.level,
    totalXp: snapshot.totalXp,
    currentStreak: summary.streakDays,
    bestStreak: summary.streakDays,
    cardsReviewed: 0,
  );
});

/// Availability state of the typed username on Create Profile.
enum UsernameAvailability {
  empty,
  invalid,
  profane,
  checking,
  available,
  taken,
  unverified,
}

class CreateProfileState {
  const CreateProfileState({
    this.username = '',
    this.avatarId = 'owl',
    this.availability = UsernameAvailability.empty,
    this.usernameError,
    this.submitting = false,
    this.failure,
  });

  final String username;
  final String avatarId;
  final UsernameAvailability availability;

  /// Precise field error (length / characters / profanity) for inline copy.
  final UsernameError? usernameError;
  final bool submitting;
  final AuthFailure? failure;

  bool get canSubmit =>
      !submitting && availability == UsernameAvailability.available;

  static const _unset = Object();

  CreateProfileState copyWith({
    String? username,
    String? avatarId,
    UsernameAvailability? availability,
    Object? usernameError = _unset,
    bool? submitting,
    Object? failure = _unset,
  }) {
    return CreateProfileState(
      username: username ?? this.username,
      avatarId: avatarId ?? this.avatarId,
      availability: availability ?? this.availability,
      usernameError: identical(usernameError, _unset)
          ? this.usernameError
          : usernameError as UsernameError?,
      submitting: submitting ?? this.submitting,
      failure: identical(failure, _unset)
          ? this.failure
          : failure as AuthFailure?,
    );
  }
}

/// Form controller for screen 05.
class CreateProfileNotifier extends Notifier<CreateProfileState> {
  Timer? _debounce;
  int _checkToken = 0;
  ProfanityFilter? _filter;

  @override
  CreateProfileState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const CreateProfileState();
  }

  void reset() {
    _debounce?.cancel();
    _checkToken++;
    state = const CreateProfileState();
  }

  void setAvatar(String avatarId) {
    state = state.copyWith(avatarId: avatarId);
  }

  Future<void> setUsername(String value) async {
    final ProfanityFilter filter =
        _filter ?? await ref.read(profanityFilterProvider.future);
    _filter = filter;
    final normalized = normalizeUsername(value);
    final error = validateUsername(normalized, filter: filter);
    _debounce?.cancel();
    final token = ++_checkToken;

    if (error != null) {
      state = state.copyWith(
        username: value,
        availability: switch (error) {
          UsernameError.empty => UsernameAvailability.empty,
          UsernameError.profane => UsernameAvailability.profane,
          _ => UsernameAvailability.invalid,
        },
        usernameError: error,
        failure: null,
      );
      return;
    }

    state = state.copyWith(
      username: normalized,
      availability: UsernameAvailability.checking,
      usernameError: null,
      failure: null,
    );
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final available = await ref
            .read(authRepositoryProvider)
            .isUsernameAvailable(normalized);
        if (token != _checkToken) return;
        state = state.copyWith(
          availability: available
              ? UsernameAvailability.available
              : UsernameAvailability.taken,
        );
      } catch (_) {
        if (token != _checkToken) return;
        state = state.copyWith(availability: UsernameAvailability.unverified);
      }
    });
  }

  Future<bool> save() async {
    if (!state.canSubmit) return false;
    final account = ref.read(currentAuthAccountProvider);
    if (account == null) {
      state = state.copyWith(
        failure: const AuthFailure(AuthFailureCode.unavailable),
      );
      return false;
    }

    state = state.copyWith(submitting: true, failure: null);
    try {
      final stats = await ref.read(initialProfileStatsProvider.future);
      final profile = UserProfile(
        uid: account.uid,
        username: state.username,
        avatarId: state.avatarId,
        level: stats.level,
        totalXp: stats.totalXp,
        currentStreak: stats.currentStreak,
        bestStreak: stats.bestStreak,
        cardsReviewed: stats.cardsReviewed,
        joinedAt: DateTime.now(),
        friendCode: generateFriendCode(),
      );
      await ref.read(authRepositoryProvider).createProfile(profile);
      state = state.copyWith(submitting: false);
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(
        submitting: false,
        failure: failure,
        availability: failure.code == AuthFailureCode.usernameTaken
            ? UsernameAvailability.taken
            : state.availability,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        submitting: false,
        failure: const AuthFailure(AuthFailureCode.unknown),
      );
      return false;
    }
  }
}

final createProfileProvider =
    NotifierProvider<CreateProfileNotifier, CreateProfileState>(
      CreateProfileNotifier.new,
    );
