import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart'
    show appDatabaseProvider, deckRepositoryProvider;
import 'package:rattha/features/importer/data/drift_import_repository.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';

final importRepositoryProvider = Provider<ImportRepository>(
  (ref) => DriftImportRepository(ref.watch(appDatabaseProvider)),
);

final parseImportProvider = Provider<ParseImport>(
  (ref) => const ParseImport(MarkdownCardParser()),
);

final buildCopyPromptProvider = Provider<BuildCopyPrompt>(
  (ref) => const BuildCopyPrompt(),
);

final detectImportDuplicatesProvider = Provider<DetectDuplicates>(
  (ref) => DetectDuplicates(ref.watch(importRepositoryProvider)),
);

final updateParsedCardProvider = Provider<UpdateParsedCard>(
  (ref) => const UpdateParsedCard(),
);

final commitImportProvider = Provider<CommitImport>(
  (ref) => CommitImport(ref.watch(importRepositoryProvider)),
);

/// Names of the top-level decks already stored on the device, lower-cased.
///
/// The preview uses this to ask the Merge / Replace / Create copy question
/// once per import when a top heading collides with an existing deck.
final existingRootDeckNamesProvider = StreamProvider<Set<String>>((ref) {
  return ref
      .watch(deckRepositoryProvider)
      .watchTree()
      .map(
        (tree) => {
          for (final node in tree) node.deck.name.trim().toLowerCase(),
        },
      );
});
