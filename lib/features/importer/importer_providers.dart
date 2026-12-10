import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart' show appDatabaseProvider;
import 'package:rattha/features/importer/data/drift_import_repository.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';

final importRepositoryProvider = Provider<ImportRepository>(
  (ref) => DriftImportRepository(ref.watch(appDatabaseProvider)),
);

final parseImportProvider = Provider<ParseImport>(
  (ref) => const ParseImport(MarkdownCardParser()),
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
