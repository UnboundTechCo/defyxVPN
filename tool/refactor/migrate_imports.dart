// Moves files to the feature-first layout and rewrites imports to match.
//
// Reads docs/refactoring/move_map.tsv (old path <TAB> new path, both under
// lib/). Every `import`/`export` of package:defyx_vpn, and every relative
// one in lib/, is resolved against where its file used to be, mapped to the
// new path and written as a package: import. `part`/`part of` lines stay
// relative: generated files move together with their source.
//
// On a branch made before the restructure, after rebasing onto it:
//   dart run tool/refactor/migrate_imports.dart --move
// moves the files that are still at their old paths (git mv), then
// rewrites the imports in lib/, test/ and tool/. Without --move it only
// rewrites. Run it again safely: it changes nothing the second time.
import 'dart:io';

const package = 'defyx_vpn';
const mapPath = 'docs/refactoring/move_map.tsv';
const roots = ['lib', 'test', 'tool'];

final _directive = RegExp(
  r'''^(\s*(?:import|export)\s+)(['"])([^'"]+)\2''',
  multiLine: true,
);

void main(List<String> args) {
  final moves = _readMoves();
  if (args.contains('--move')) _gitMove(moves);

  final previous = {for (final e in moves.entries) e.value: e.key};
  var changed = 0;
  for (final file in _dartFiles()) {
    final path = file.path.replaceAll(r'\', '/');
    // Where this file was when its imports were written.
    final oldPath = previous[path] ?? path;
    final text = file.readAsStringSync();
    final updated = text.replaceAllMapped(_directive, (match) {
      final uri = _rewrite(match[3]!, oldPath, moves);
      return uri == null ? match[0]! : '${match[1]}${match[2]}$uri${match[2]}';
    });
    if (updated != text) {
      file.writeAsStringSync(updated);
      changed++;
    }
  }
  stdout.writeln('Rewrote imports in $changed files.');
}

/// The new URI for [uri] written in [oldPath], or null to leave it alone.
String? _rewrite(String uri, String oldPath, Map<String, String> moves) {
  final String? target;
  if (uri.startsWith('package:$package/')) {
    target = 'lib/${uri.substring('package:$package/'.length)}';
  } else if (!uri.contains(':') && oldPath.startsWith('lib/')) {
    target = _resolve(oldPath, uri);
  } else if (!uri.contains(':')) {
    // A relative import outside lib/ (test helpers): only follow it into lib.
    final resolved = _resolve(oldPath, uri);
    if (!resolved.startsWith('lib/')) return null;
    target = resolved;
  } else {
    return null;
  }
  if (!target.startsWith('lib/')) return null;
  final moved = moves[target] ?? target;
  final result = 'package:$package/${moved.substring('lib/'.length)}';
  return result == uri ? null : result;
}

/// [relative] resolved against the directory of [from], normalized.
String _resolve(String from, String relative) {
  final parts = from.split('/')..removeLast();
  for (final segment in relative.split('/')) {
    if (segment == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (segment != '.' && segment.isNotEmpty) {
      parts.add(segment);
    }
  }
  return parts.join('/');
}

Map<String, String> _readMoves() {
  final moves = <String, String>{};
  for (final line in File(mapPath).readAsLinesSync()) {
    final columns = line.split('\t');
    if (columns.length != 2 || columns[0] == columns[1]) continue;
    moves[columns[0].trim()] = columns[1].trim();
  }
  return moves;
}

void _gitMove(Map<String, String> moves) {
  var count = 0;
  for (final MapEntry(key: from, value: to) in moves.entries) {
    if (!File(from).existsSync()) continue;
    if (File(to).existsSync()) {
      stderr.writeln('Not moving $from: $to already exists.');
      continue;
    }
    Directory(File(to).parent.path).createSync(recursive: true);
    final result = Process.runSync('git', ['mv', from, to]);
    if (result.exitCode != 0) {
      stderr.writeln('git mv $from $to failed: ${result.stderr}');
      exit(1);
    }
    count++;
  }
  _removeEmptyDirectories(Directory('lib'));
  stdout.writeln('Moved $count files.');
}

void _removeEmptyDirectories(Directory dir) {
  for (final child in dir.listSync().whereType<Directory>()) {
    _removeEmptyDirectories(child);
  }
  if (dir.path != 'lib' && dir.listSync().isEmpty) dir.deleteSync();
}

Iterable<File> _dartFiles() sync* {
  for (final root in roots) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    yield* dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart') && !_generated(file));
  }
}

/// Written by `flutter gen-l10n`, which keeps its relative imports: a
/// rewrite would only be undone on the next build.
bool _generated(File file) =>
    file.uri.pathSegments.last.startsWith('app_localizations') &&
    file.parent.path.endsWith('l10n');
