// Checks lib/ imports against the dependency rules in
// docs/refactoring/REFACTORING_PLAN.md §3.1:
//
//   app ──► features ──► core        shared ──► core
//
// - core/ imports nothing from features/, shared/ or app/.
// - shared/ imports nothing from features/ or app/.
// - Only app/ (and main.dart) import app/: features ask for navigation and
//   dialogs through ports that app/ implements.
// - Inside a feature, domain/ imports only domain/ and no Flutter UI;
//   data/ imports only domain/ and data/; application/ never imports
//   presentation/.
// - Across features, only domain/ and application/ may be imported.
//
// Usage: dart run tool/check_layers.dart   (exit code 1 on violations)
import 'dart:io';

const package = 'package:defyx_vpn/';

final _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
const _flutterUi = [
  'package:flutter/material.dart',
  'package:flutter/widgets.dart',
  'package:flutter/cupertino.dart',
];

void main() {
  final violations = <String>[];
  for (final file in Directory('lib').listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    final from = file.path.replaceAll(r'\', '/').substring('lib/'.length);
    if (from.endsWith('.g.dart') || from.endsWith('.freezed.dart')) continue;
    for (final match in _import.allMatches(file.readAsStringSync())) {
      final problem = _check(from, match[1]!);
      if (problem != null) violations.add('lib/$from → ${match[1]}: $problem');
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('Layers OK: no dependency-rule violations.');
    return;
  }
  stderr.writeln('${violations.length} dependency-rule violations:');
  violations.sort();
  for (final violation in violations) {
    stderr.writeln('  $violation');
  }
  exitCode = 1;
}

/// Why [from] (a path under lib/) may not import [uri], or null if it may.
String? _check(String from, String uri) {
  final fromLayer = _Location(from);
  if (_flutterUi.contains(uri) && fromLayer.layer == 'domain') {
    return 'domain code must not depend on Flutter UI';
  }
  if (!uri.startsWith(package)) return null;
  final to = _Location(uri.substring(package.length));

  if (to.root == 'app' && fromLayer.root != 'app' && from != 'main.dart') {
    return 'only app/ may import app/';
  }
  switch (fromLayer.root) {
    case 'core':
      if (const {'features', 'shared', 'app'}.contains(to.root)) {
        return 'core/ must not import ${to.root}/';
      }
    case 'shared':
      if (const {'features', 'app'}.contains(to.root)) {
        return 'shared/ must not import ${to.root}/';
      }
    case 'features':
      if (to.root != 'features') return null;
      if (to.feature != fromLayer.feature) {
        return const {'domain', 'application'}.contains(to.layer)
            ? null
            : 'other features may only be used through their domain/ '
                  'or application/';
      }
      return _checkInsideFeature(fromLayer.layer, to.layer);
  }
  return null;
}

String? _checkInsideFeature(String? from, String? to) {
  switch (from) {
    case 'domain':
      if (to != 'domain') return 'domain/ must not import $to/';
    case 'data':
      if (to != 'domain' && to != 'data') return 'data/ must not import $to/';
    case 'application':
      if (to == 'presentation') {
        return 'application/ must not import presentation/';
      }
  }
  return null;
}

/// Where a file sits: its top folder under lib/ and, in features/, the
/// feature and the layer.
class _Location {
  _Location(String path) : parts = path.split('/');

  final List<String> parts;

  String get root => parts.length > 1 ? parts.first : '';

  String? get feature =>
      root == 'features' && parts.length > 2 ? parts[1] : null;

  String? get layer {
    if (root == 'features') return parts.length > 3 ? parts[2] : null;
    return null;
  }
}
