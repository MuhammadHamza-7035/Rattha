// Measures Markdown parsing for a generated 500-card file on the current host.
//
// Run from the repository root with:
//   dart run tool/benchmark_500_import.dart
//
// The end-to-end parsing + duplicate-check + in-memory SQLite commit benchmark
// is in test/performance/import_500_benchmark_test.dart and runs with
// `flutter test test/performance/import_500_benchmark_test.dart`.

import 'dart:io';

import 'package:rattha/features/importer/domain/markdown_card_parser.dart';

void main() {
  final source = StringBuffer('# Benchmark deck\n');
  for (var index = 0; index < 500; index++) {
    source
      ..writeln('Q: What is benchmark concept $index?')
      ..writeln('A: Benchmark answer number $index.')
      ..writeln();
  }

  final timer = Stopwatch()..start();
  final preview = const MarkdownCardParser().parse(source.toString());
  timer.stop();

  stdout.writeln('Cards parsed: ${preview.okCount}');
  stdout.writeln('Parse: ${timer.elapsedMilliseconds} ms');
  stdout.writeln(
    'Under 3 seconds: ${timer.elapsed < const Duration(seconds: 3)}',
  );
}
