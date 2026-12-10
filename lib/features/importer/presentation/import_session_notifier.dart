import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';
import 'package:rattha/features/importer/importer_providers.dart';

class ImportSessionState {
  const ImportSessionState({
    this.rawText = '',
    this.preview,
    this.options = const ImportOptions(),
    this.error,
    this.isCommitting = false,
    this.result,
  });

  final String rawText;
  final ImportPreview? preview;
  final ImportOptions options;
  final String? error;
  final bool isCommitting;
  final ImportCommitResult? result;

  ImportSessionState copyWith({
    String? rawText,
    Object? preview = _notSet,
    ImportOptions? options,
    Object? error = _notSet,
    bool? isCommitting,
    Object? result = _notSet,
  }) => ImportSessionState(
    rawText: rawText ?? this.rawText,
    preview: identical(preview, _notSet)
        ? this.preview
        : preview as ImportPreview?,
    options: options ?? this.options,
    error: identical(error, _notSet) ? this.error : error as String?,
    isCommitting: isCommitting ?? this.isCommitting,
    result: identical(result, _notSet)
        ? this.result
        : result as ImportCommitResult?,
  );
}

const _notSet = Object();

class ImportSessionNotifier extends Notifier<ImportSessionState> {
  @override
  ImportSessionState build() => const ImportSessionState();

  Future<void> setText(String text) => _loadText(text);

  Future<void> pickFile(List<int> bytes) =>
      _loadText(utf8.decode(bytes, allowMalformed: true));

  Future<void> _loadText(String text) async {
    state = state.copyWith(
      rawText: text,
      preview: null,
      error: null,
      result: null,
    );
    try {
      final parsed = ref.read(parseImportProvider)(text);
      final preview = await ref.read(detectImportDuplicatesProvider)(parsed);
      if (state.rawText != text) return;
      state = state.copyWith(preview: preview, error: null);
    } on FormatException catch (error) {
      if (state.rawText != text) return;
      state = state.copyWith(preview: null, error: error.message.toString());
    }
  }

  void setOptions(ImportOptions options) {
    state = state.copyWith(options: options);
  }

  void fixCard(
    ParsedCard card, {
    required String question,
    required String answer,
    String? hint,
    String? source,
    List<String>? tags,
    bool? reversed,
  }) {
    final preview = state.preview;
    if (preview == null) return;
    final updated = ref.read(updateParsedCardProvider)(
      card,
      question: question,
      answer: answer,
      hint: hint,
      source: source,
      tags: tags,
      reversed: reversed,
    );
    var found = false;
    final tree = _mapTree(preview.tree, (candidate) {
      if (!found && identical(candidate, card)) {
        found = true;
        return updated;
      }
      return candidate;
    });
    if (found) state = state.copyWith(preview: preview.copyWith(tree: tree));
  }

  void deleteCard(ParsedCard card) {
    final preview = state.preview;
    if (preview == null) return;
    var found = false;
    List<ParsedDeckNode> removeFrom(Iterable<ParsedDeckNode> nodes) => [
      for (final node in nodes)
        node.copyWith(
          cards: node.cards
              .where((candidate) {
                if (!found && identical(candidate, card)) {
                  found = true;
                  return false;
                }
                return true;
              })
              .toList(growable: false),
          children: removeFrom(node.children),
        ),
    ];
    final tree = removeFrom(preview.tree);
    if (found) state = state.copyWith(preview: preview.copyWith(tree: tree));
  }

  List<ParsedCard> viewDuplicates() {
    final preview = state.preview;
    if (preview == null) return const [];
    return [
      for (final card in _allCards(preview.tree))
        if (card.status == ParsedCardStatus.duplicate) card,
    ];
  }

  Future<ImportCommitResult?> commit() async {
    final preview = state.preview;
    if (preview == null) return null;
    state = state.copyWith(isCommitting: true, error: null);
    try {
      final result = await ref.read(commitImportProvider)(
        preview,
        state.options,
      );
      state = state.copyWith(isCommitting: false, result: result);
      return result;
    } catch (error) {
      state = state.copyWith(isCommitting: false, error: error.toString());
      rethrow;
    }
  }
}

List<ParsedDeckNode> _mapTree(
  Iterable<ParsedDeckNode> nodes,
  ParsedCard Function(ParsedCard) update,
) => [
  for (final node in nodes)
    node.copyWith(
      cards: node.cards.map(update).toList(growable: false),
      children: _mapTree(node.children, update),
    ),
];

Iterable<ParsedCard> _allCards(Iterable<ParsedDeckNode> nodes) sync* {
  for (final node in nodes) {
    yield* node.cards;
    yield* _allCards(node.children);
  }
}

final importSessionNotifierProvider =
    NotifierProvider<ImportSessionNotifier, ImportSessionState>(
      ImportSessionNotifier.new,
    );
