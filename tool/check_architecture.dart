// Architecture guard for Rattha (AGENTS.md §4).
//
// Run from the repository root:
//
//   dart run tool/check_architecture.dart
//
// Or when the Flutter toolchain is active:
//
//   flutter pub run tool/check_architecture.dart
//
// The check fails (exit code 1) when:
//   1. a `domain/` file imports Flutter, Drift, Firebase, or a Flutter-only
//      plugin (domain must stay pure Dart);
//   2. a feature imports another feature's `data/` or `presentation/` layer;
//   3. a `core/` file imports any feature.
//
// Exit code 0 means the rules hold.

import 'dart:io';

import 'package:path/path.dart' as p;

const _lib = 'lib';
const _features = 'lib/features';
const _core = 'lib/core';

/// Packages that are not allowed anywhere in `domain/`.
const _domainForbiddenPrefixes = <String>[
  'package:flutter',
  'package:material_ui',
  'package:drift',
  'package:firebase',
  'package:cloud_firestore',
  'package:google_sign_in',
  'package:shared_preferences',
  'package:path_provider',
  'package:go_router',
  'package:flutter_local_notifications',
];

final _importPattern = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

void main(List<String> args) {
  final root = Directory(args.isNotEmpty ? args.first : Directory.current.path);
  final libDir = Directory(p.join(root.path, _lib));
  if (!libDir.existsSync()) {
    stderr.writeln('check_architecture: no lib/ directory under ${root.path}');
    exit(2);
  }

  final files =
      libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final violations = <String>[];
  for (final file in files) {
    final relative = _relativePosix(root.path, file.path);
    final source = file.readAsStringSync();
    final imports = _imports(source);
    final feature = _featureOf(relative);

    for (final uri in imports) {
      final target = _resolve(relative, uri);
      if (target == null) continue;

      if (relative.startsWith('$_core/') && target.startsWith('$_features/')) {
        violations.add('$relative (core) imports $uri -> $target (feature)');
        continue;
      }

      if (feature == null) continue;

      if (_isDomain(relative) && _forbiddenDomainImport(uri)) {
        violations.add('$relative (domain) imports $uri');
        continue;
      }

      final targetFeature = _featureOf(target);
      if (targetFeature == null || targetFeature == feature) continue;
      final layer = _layerOf(target);
      if (layer == 'data' || layer == 'presentation') {
        violations.add(
          '$relative ($feature) imports $target ($layer of $targetFeature)',
        );
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('Architecture OK — ${files.length} Dart files checked.');
    exit(0);
  }

  stderr.writeln('Architecture violations (${violations.length}):');
  for (final violation in violations) {
    stderr.writeln('  - $violation');
  }
  stderr.writeln();
  stderr.writeln('See AGENTS.md §4 for the dependency rules.');
  exit(1);
}

List<String> _imports(String source) {
  return [
    for (final match in _importPattern.allMatches(source)) ?match.group(1),
  ];
}

String _relativePosix(String root, String filePath) {
  final relative = p.relative(filePath, from: root);
  return relative.replaceAll(r'\', '/');
}

/// `lib/features/<name>/...` -> `<name>`; otherwise `null`.
String? _featureOf(String posixPath) {
  if (!posixPath.startsWith('$_features/')) return null;
  final rest = posixPath.substring('$_features/'.length);
  final slash = rest.indexOf('/');
  return slash == -1 ? null : rest.substring(0, slash);
}

/// `data` or `presentation` when the file sits in that layer, else `null`.
String? _layerOf(String posixPath) {
  if (posixPath.contains('/data/')) return 'data';
  if (posixPath.contains('/presentation/')) return 'presentation';
  return null;
}

bool _isDomain(String posixPath) => posixPath.contains('/domain/');

bool _forbiddenDomainImport(String uri) =>
    _domainForbiddenPrefixes.any(uri.startsWith);

/// Resolves an import URI to a repository-relative posix path, or `null` when
/// it points outside `lib/` or at an external package.
String? _resolve(String fromFile, String uri) {
  if (uri.startsWith('dart:')) return null;
  if (uri.startsWith('package:rattha/')) {
    return p.posix.normalize(
      '$_lib/${uri.substring('package:rattha/'.length)}',
    );
  }
  if (uri.startsWith('package:') || uri.contains(':')) return null;

  final resolved = p.posix.normalize(
    p.posix.join(p.posix.dirname(fromFile), uri),
  );
  if (!resolved.startsWith('$_lib/')) return null;
  return resolved;
}
