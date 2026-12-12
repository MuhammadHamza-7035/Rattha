import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/decks/presentation/deck_providers.dart';

/// Values shown on screen 17.
///
/// [settings] already has every ancestor merged in by
/// `DeckRepository.getEffectiveSettings`; the getters fill the gaps with the
/// app defaults from the design (20 new / 150 reviews / shuffle on / 90 %).
class DeckSettingsState {
  const DeckSettingsState({
    required this.deck,
    required this.settings,
    required this.isCustom,
    this.parentName,
  });

  final Deck deck;
  final DeckSettings settings;

  /// True once this deck owns a settings row instead of inheriting one.
  final bool isCustom;

  final String? parentName;

  int get newPerDay => settings.newPerDay ?? 20;
  int get maxReviewsPerDay => settings.maxReviewsPerDay ?? 150;
  bool get shuffleNew => settings.shuffleNew ?? true;
  bool get shuffleReviews => settings.shuffleReviews ?? true;

  /// 0.70 – 0.97.
  double get targetRetention => settings.targetRetention ?? 0.9;

  int get targetRetentionPercent => (targetRetention * 100).round();
}

/// Loads the effective deck settings and persists every change immediately.
class DeckSettingsNotifier extends AsyncNotifier<DeckSettingsState> {
  DeckSettingsNotifier(this.deckId);

  final String deckId;

  @override
  Future<DeckSettingsState> build() async {
    final repository = ref.watch(deckRepositoryProvider);
    final tree = await ref.watch(deckTreeProvider.future);
    final node = findDeckNode(tree, deckId);
    if (node == null) {
      throw StateError('Deck not found: $deckId');
    }
    return DeckSettingsState(
      deck: node.deck,
      settings: await repository.getEffectiveSettings(deckId),
      isCustom: node.deck.settingsId != null,
      parentName: node.deck.parentId == null
          ? null
          : findDeckName(tree, node.deck.parentId!),
    );
  }

  /// Copies the inherited values into a settings row owned by this deck.
  Future<void> customize() => _persist(_with());

  Future<void> setNewPerDay(int value) =>
      _persist(_with(newPerDay: value.clamp(0, 999)));

  Future<void> setMaxReviewsPerDay(int value) =>
      _persist(_with(maxReviewsPerDay: value.clamp(0, 9999)));

  Future<void> setShuffleNew(bool value) => _persist(_with(shuffleNew: value));

  Future<void> setShuffleReviews(bool value) =>
      _persist(_with(shuffleReviews: value));

  Future<void> setTargetRetention(double value) =>
      _persist(_with(targetRetention: value.clamp(0.70, 0.97)));

  DeckSettings _with({
    int? newPerDay,
    int? maxReviewsPerDay,
    bool? shuffleNew,
    bool? shuffleReviews,
    double? targetRetention,
  }) {
    final current = state.requireValue;
    return DeckSettings(
      newPerDay: newPerDay ?? current.newPerDay,
      maxReviewsPerDay: maxReviewsPerDay ?? current.maxReviewsPerDay,
      shuffleNew: shuffleNew ?? current.shuffleNew,
      shuffleReviews: shuffleReviews ?? current.shuffleReviews,
      targetRetention: targetRetention ?? current.targetRetention,
    );
  }

  Future<void> _persist(DeckSettings next) async {
    final current = state.requireValue;
    await ref.read(deckRepositoryProvider).updateSettings(deckId, next);
    state = AsyncData(
      DeckSettingsState(
        deck: current.deck,
        settings: next,
        isCustom: true,
        parentName: current.parentName,
      ),
    );
  }
}

final deckSettingsProvider = AsyncNotifierProvider.autoDispose
    .family<DeckSettingsNotifier, DeckSettingsState, String>(
      DeckSettingsNotifier.new,
    );
