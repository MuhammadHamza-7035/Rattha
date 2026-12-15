import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/database/app_database.dart';
import 'package:rattha/features/importer/data/drift_import_repository.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';

void main() {
  test(
    '500-card parse, duplicate check, and local commit complete under 3 s',
    () async {
      final source = StringBuffer('# Benchmark deck\n');
      for (var index = 0; index < 500; index++) {
        source
          ..writeln('Q: What is benchmark concept $index?')
          ..writeln('A: Benchmark answer number $index.')
          ..writeln();
      }

      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftImportRepository(database);
      // Match the in-app path: the database is opened during app startup before
      // the user selects and imports a file.
      await database.select(database.decks).get();
      final total = Stopwatch()..start();
      final parse = Stopwatch()..start();
      final preview = const ParseImport()(source.toString());
      parse.stop();
      final duplicateCheck = Stopwatch()..start();
      final checked = await DetectDuplicates(repository)(preview);
      duplicateCheck.stop();
      final commit = Stopwatch()..start();
      final result = await CommitImport(repository)(
        checked,
        const ImportOptions(),
      );
      commit.stop();
      total.stop();

      expect(result.importedCards, 500);
      stdout.writeln('500-card parse: ${parse.elapsedMilliseconds} ms');
      stdout.writeln(
        '500-card duplicate check: ${duplicateCheck.elapsedMilliseconds} ms',
      );
      stdout.writeln('500-card commit: ${commit.elapsedMilliseconds} ms');
      stdout.writeln('500-card total: ${total.elapsedMilliseconds} ms');
      expect(total.elapsed, lessThan(const Duration(seconds: 3)));
    },
  );
}
