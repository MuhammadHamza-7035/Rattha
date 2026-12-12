import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';

/// Presentation state of screen 15.
class DeckDetailState {
  const DeckDetailState({
    this.query = '',
    this.appliedQuery = '',
    this.tag,
    this.entries = const <DeckCardEntry>[],
    this.isLoading = true,
    this.hasError = false,
  });

  /// Text currently in the search box.
  final String query;

  /// Debounced [query] that drives the visible list.
  final String appliedQuery;

  /// Selected tag filter, `null` for "All".
  final String? tag;

  /// Every card of the deck, both directions, unfiltered.
  final List<DeckCardEntry> entries;

  final bool isLoading;
  final bool hasError;

  bool get hasFilters => appliedQuery.trim().isNotEmpty || tag != null;

  /// Cards after applying the debounced search and the tag filter.
  List<DeckCardEntry> get visibleEntries {
    final needle = appliedQuery.trim().toLowerCase();
    final selectedTag = tag?.toLowerCase();
    return [
      for (final entry in entries)
        if (_matches(entry.note, needle, selectedTag)) entry,
    ];
  }

  /// Distinct tags of every card in the deck, sorted alphabetically.
  List<String> get tags {
    final unique = <String>{};
    for (final entry in entries) {
      unique.addAll(entry.note.tags);
    }
    return unique.toList()..sort();
  }

  static bool _matches(Note note, String needle, String? tag) {
    if (tag != null && !note.tags.any((value) => value.toLowerCase() == tag)) {
      return false;
    }
    if (needle.isEmpty) return true;
    return [
      note.question,
      note.answer,
      note.hint,
      note.source,
    ].whereType<String>().any((field) => field.toLowerCase().contains(needle));
  }

  DeckDetailState copyWith({
    String? query,
    String? appliedQuery,
    Object? tag = _notSet,
    List<DeckCardEntry>? entries,
    bool? isLoading,
    bool? hasError,
  }) => DeckDetailState(
    query: query ?? this.query,
    appliedQuery: appliedQuery ?? this.appliedQuery,
    tag: identical(tag, _notSet) ? this.tag : tag as String?,
    entries: entries ?? this.entries,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
  );
}

const _notSet = Object();

/// Debounced search + tag filter for one deck, plus deck deletion.
class DeckDetailNotifier extends Notifier<DeckDetailState> {
  DeckDetailNotifier(this.deckId);

  /// Keeps typing from re-filtering on every keystroke.
  static const debounceDuration = Duration(milliseconds: 250);

  final String deckId;

  Timer? _debounce;
  StreamSubscription<List<DeckCardEntry>>? _subscription;

  @override
  DeckDetailState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _subscription?.cancel();
    });
    _subscription = ref
        .watch(cardRepositoryProvider)
        .watchDeckCards(deckId)
        .listen(
          (entries) => state = state.copyWith(
            entries: entries,
            isLoading: false,
            hasError: false,
          ),
          onError: (Object _) =>
              state = state.copyWith(isLoading: false, hasError: true),
        );
    return const DeckDetailState();
  }

  /// Called on every keystroke; [appliedQuery] follows after the debounce.
  void setQuery(String value) {
    state = state.copyWith(query: value);
    _debounce?.cancel();
    _debounce = Timer(debounceDuration, () {
      state = state.copyWith(appliedQuery: value);
    });
  }

  /// `null` selects every card ("All" chip).
  void setTag(String? value) {
    state = state.copyWith(tag: value);
  }

  /// Deletes this deck, its sub-decks, notes, and review history.
  Future<void> deleteDeck() => ref.read(deckRepositoryProvider).delete(deckId);
}

final deckDetailProvider = NotifierProvider.autoDispose
    .family<DeckDetailNotifier, DeckDetailState, String>(
      DeckDetailNotifier.new,
    );
