/// A crash or recovered panic in DXcore, the Go core. Its text is Go's first
/// line ("panic: ...", "fatal error: ..."), which Crashlytics shows as the
/// issue title.
class GoCrash implements Exception {
  GoCrash(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A Go traceback, read so Crashlytics gets real frames: Go text passed as a
/// Dart stack trace has none, so every Go crash would share one frameless
/// issue.
class GoTrace {
  GoTrace._(this.summary, this.stackTrace);

  /// The first line, e.g. "panic: runtime error: index out of range".
  final String summary;

  /// The crashing goroutine's frames, culprit first, in the Dart VM format
  /// the Crashlytics plugin parses.
  final StackTrace stackTrace;

  // `\t/path/to/file.go:123 +0x1c`
  static final _fileLine = RegExp(r'^\t(.+):(\d+)(?: \+0x[0-9a-f]+)?$');
  // A call's argument list, e.g. `(0x1, {0x2, 0x3})` or `(...)`.
  static final _args = RegExp(r'\([^()]*\)$');

  static GoTrace parse(String text, {String? fallbackSummary}) {
    final lines = text.split('\n').map((l) => l.trimRight()).toList();

    final summary =
        fallbackSummary ??
        lines
            .firstWhere(
              (l) => l.trim().isNotEmpty && !l.startsWith('goroutine '),
              orElse: () => 'Go crash',
            )
            .trim();

    // The first goroutine is the one that crashed (or, for debug.Stack(),
    // the one that recovered).
    final frames = <({String function, String file, int line})>[];
    final start = lines.indexWhere((l) => l.startsWith('goroutine '));
    if (start >= 0) {
      for (var i = start + 1; i + 1 < lines.length; i++) {
        final call = lines[i];
        if (call.isEmpty) break; // End of the goroutine.
        final location = _fileLine.firstMatch(lines[i + 1]);
        if (call.startsWith('\t') || location == null) continue;
        final function = call
            .replaceFirst(RegExp(r'^created by '), '')
            .replaceFirst(RegExp(r' in goroutine \d+$'), '')
            .replaceFirst(_args, '');
        frames.add((
          function: function,
          file: location.group(1)!,
          line: int.parse(location.group(2)!),
        ));
        i++;
      }
    }

    // Culprit first: what called panic(), else past the runtime's own frames
    // (throw, fatal, sigpanic).
    var culprit = frames.indexWhere((f) => f.function == 'panic') + 1;
    if (culprit == 0) {
      culprit = frames.indexWhere(
        (f) =>
            !f.function.startsWith('runtime.') &&
            !f.function.startsWith('internal/runtime/'),
      );
    }
    final shown = culprit > 0 && culprit < frames.length
        ? frames.sublist(culprit)
        : frames;

    final buffer = StringBuffer();
    for (var i = 0; i < shown.length; i++) {
      final f = shown[i];
      // Without the package path: `common.(*AppState).Stop`.
      final member = f.function.split('/').last;
      final uri = f.file.startsWith('/') ? 'file://${f.file}' : f.file;
      buffer.writeln('#${i.toString().padRight(6)} $member ($uri:${f.line})');
    }
    return GoTrace._(summary, StackTrace.fromString(buffer.toString()));
  }
}
