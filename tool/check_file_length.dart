// Fails when a hand-written Dart file is longer than [maxLines].
//
// Files that were already too long when the limit was introduced are listed
// in tool/file_length_allowlist.txt with their line count at that time. A
// listed file may shrink but never grow, and its entry must be removed once
// it fits the limit, so the allowlist only ever gets shorter.
//
// Usage:
//   dart run tool/check_file_length.dart            check (CI)
//   dart run tool/check_file_length.dart --baseline print an allowlist of the
//                                                   files that are too long now
import 'dart:io';

const maxLines = 200;
const allowlistPath = 'tool/file_length_allowlist.txt';
const scannedRoots = ['lib', 'test', 'tool'];

/// Generated code is exempt; see docs/refactoring/REFACTORING_PLAN.md §4.3.
bool isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.startsWith('lib/l10n/app_localizations') ||
    path == 'lib/firebase_options.dart';

void main(List<String> args) {
  final lengths = _scan();
  if (args.contains('--baseline')) {
    _printBaseline(lengths);
    return;
  }
  final allowlist = _readAllowlist();
  final problems = <String>[
    for (final MapEntry(key: path, value: lines) in lengths.entries)
      ?_problemFor(path, lines, allowlist[path]),
    for (final path in allowlist.keys)
      if (!lengths.containsKey(path))
        '$path: listed in $allowlistPath but no longer exists; '
            'remove or rename the entry',
  ];

  if (problems.isEmpty) {
    stdout.writeln(
      'File length OK: ${lengths.length} files checked, '
      '${allowlist.length} still on the allowlist.',
    );
    return;
  }
  stderr.writeln('File length check failed (limit: $maxLines lines):');
  for (final problem in problems) {
    stderr.writeln('  $problem');
  }
  exitCode = 1;
}

String? _problemFor(String path, int lines, int? allowed) {
  if (allowed == null) {
    return lines > maxLines ? '$path: $lines lines, split it up' : null;
  }
  if (lines <= maxLines) {
    return '$path: now $lines lines, remove it from $allowlistPath';
  }
  if (lines > allowed) {
    return '$path: grew from $allowed to $lines lines; allowlisted files '
        'may only shrink';
  }
  return null;
}

Map<String, int> _scan() {
  final lengths = <String, int>{};
  for (final root in scannedRoots) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (isGenerated(path)) continue;
      lengths[path] = _countLines(entity);
    }
  }
  return lengths;
}

/// Counts lines the way `wc -l` does, plus a final line with no newline.
int _countLines(File file) {
  final text = file.readAsStringSync();
  if (text.isEmpty) return 0;
  final newlines = '\n'.allMatches(text).length;
  return text.endsWith('\n') ? newlines : newlines + 1;
}

Map<String, int> _readAllowlist() {
  final file = File(allowlistPath);
  if (!file.existsSync()) return {};
  final entries = <String, int>{};
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length != 2 || int.tryParse(parts[0]) == null) {
      stderr.writeln('Malformed line in $allowlistPath: "$raw"');
      exit(2);
    }
    entries[parts[1]] = int.parse(parts[0]);
  }
  return entries;
}

void _printBaseline(Map<String, int> lengths) {
  final tooLong = lengths.entries.where((e) => e.value > maxLines).toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  stdout.writeln('# Files over $maxLines lines: <lines> <path>.');
  stdout.writeln(
    '# Entries may only shrink or be removed. See '
    'docs/refactoring/REFACTORING_PLAN.md §4.3.',
  );
  for (final entry in tooLong) {
    stdout.writeln('${entry.value} ${entry.key}');
  }
}
