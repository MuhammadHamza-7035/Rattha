import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';

/// Live deck tree with per-deck due / new / learning counts.
///
/// Deck management owns its own stream so it never reaches into the Home
/// feature's presentation layer.
final deckTreeProvider = StreamProvider<List<DeckTreeNode>>(
  (ref) => ref.watch(deckRepositoryProvider).watchTree(),
);

/// Depth-first lookup of one deck node inside [nodes].
DeckTreeNode? findDeckNode(List<DeckTreeNode> nodes, String deckId) {
  for (final node in nodes) {
    if (node.deck.id == deckId) return node;
    final match = findDeckNode(node.children, deckId);
    if (match != null) return match;
  }
  return null;
}

/// Name of the deck with [deckId], or `null` when it is not in the tree.
String? findDeckName(List<DeckTreeNode> nodes, String deckId) {
  return findDeckNode(nodes, deckId)?.deck.name;
}
