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

  /// The first line, e.g. "panic: runtime error: index out of range". When
  /// Go's own line is missing (see [_reasonOf]), what the frames show, e.g.
  /// "fatal error in runtime.newstack: stack overflow".
  final String summary;

  /// The crashing goroutine's frames, culprit first, in the Dart VM format
  /// the Crashlytics plugin parses.
  final StackTrace stackTrace;

  // `\t/path/to/file.go:123 +0x1c`, and at GOTRACEBACK=system or crash, the
  // level of the Android and iOS core (a Go library aborts on a crash),
  // ` fp=0x… sp=0x… pc=0x…` after it. Missing that dropped every frame but
  // the inlined ones and "created by".
  static final _fileLine = RegExp(
    r'^\t(.+?):(\d+)(?: \+0x[0-9a-f]+)?'
    r'(?: fp=0x[0-9a-f]+ sp=0x[0-9a-f]+ pc=0x[0-9a-f]+)?$',
  );
  // A call's argument list, e.g. `(0x1, {0x2, 0x3})` or `(...)`.
  static final _args = RegExp(r'\([^()]*\)$');

  static GoTrace parse(String text, {String? fallbackSummary}) {
    final lines = text.split('\n').map((l) => l.trimRight()).toList();

    // "runtime stack:" is the system stack a fatal error was thrown on, and
    // the first goroutine is the one that crashed (or, for debug.Stack(),
    // the one that recovered).
    final runtimeStack = _framesAfter(lines, (l) => l == 'runtime stack:');
    var frames = _framesAfter(lines, (l) => l.startsWith('goroutine '));
    if (frames.isEmpty) frames = runtimeStack;

    final first = lines.firstWhere(
      (l) => l.trim().isNotEmpty,
      orElse: () => '',
    );
    final summary =
        fallbackSummary ??
        (first == 'runtime stack:' || first.startsWith('goroutine ')
            ? _reasonOf(runtimeStack.isNotEmpty ? runtimeStack : frames)
            : first.trim().isEmpty
            ? 'Go crash'
            : first.trim());

    // In a stack overflow Go keeps the innermost and outermost frames of
    // one recursion, entered wherever the stack ran out. Starting at the
    // outermost recursive call makes one issue of it, blamed on that call.
    if (summary.contains('stack overflow') ||
        text.contains('goroutine stack exceeds')) {
      frames = frames.sublist(_recursionStart(frames));
    }

    // Culprit first: what called panic(), else past the runtime's own frames
    // (throw, fatal, sigpanic).
    var culprit = frames.indexWhere((f) => f.function == 'panic') + 1;
    if (culprit == 0) culprit = frames.indexWhere((f) => !_isRuntime(f));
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

  /// The frames of the first section whose header [isHeader] matches, up to
  /// the blank line that ends it.
  static List<_GoFrame> _framesAfter(
    List<String> lines,
    bool Function(String) isHeader,
  ) {
    final frames = <_GoFrame>[];
    final start = lines.indexWhere(isHeader);
    if (start < 0) return frames;
    for (var i = start + 1; i + 1 < lines.length; i++) {
      final call = lines[i];
      if (call.isEmpty) break;
      final location = _fileLine.firstMatch(lines[i + 1]);
      // Also skips "...N frames elided..." and "goroutine running on other
      // thread; stack unavailable".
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
    return frames;
  }

  static bool _isRuntime(_GoFrame f) =>
      f.function.startsWith('runtime.') ||
      f.function.startsWith('internal/runtime/');

  /// What a fatal error was, from the frames it was thrown in. Go prints
  /// `fatal error: …` before it starts copying its output to the
  /// crash file (debug.SetCrashOutput), so that line never gets there: the
  /// file begins at "runtime stack:", or at the crashing goroutine. The
  /// function that called throw() tells most reasons apart.
  static String _reasonOf(List<_GoFrame> frames) {
    final thrown = frames.indexWhere((f) => _throws.contains(f.function));
    if (thrown < 0 || thrown + 1 >= frames.length) return 'Go fatal error';
    final thrower = frames[thrown + 1].function;
    final reason = frames[thrown].function == 'internal/runtime/maps.fatal'
        ? 'concurrent map access'
        : _reasons[thrower];
    return reason == null
        ? 'fatal error in $thrower'
        : 'fatal error in $thrower: $reason';
  }

  static const _throws = {
    'runtime.throw',
    'runtime.fatal',
    'internal/runtime/maps.fatal',
    'sync.fatal',
    'sync.throw',
    'internal/sync.fatal',
    'internal/sync.throw',
  };

  // The callers of throw() that have one reason (Go 1.27, Android and iOS).
  static const _reasons = {
    'runtime.newstack': 'stack overflow',
    'runtime.(*mcache).refill': 'out of memory',
    'runtime.(*mcache).allocLarge': 'out of memory',
    'runtime.stackalloc': 'out of memory',
    'runtime.stackpoolalloc': 'out of memory',
    'runtime.getempty': 'out of memory',
    'runtime.rawruneslice': 'out of memory',
    'runtime.persistentalloc1': 'out of memory',
    'runtime.recordspan': 'out of memory',
    'runtime.newArenaMayUnlock': 'out of memory',
    'runtime.newosproc': 'failed to create a new OS thread',
    'runtime.checkmcount': 'too many OS threads',
    'runtime.sigpanic': 'unexpected signal during runtime execution',
  };

  /// Where the outermost round of a recursion starts: just inside the
  /// second-outermost call of the outermost function that recurs. 0 when
  /// nothing recurs.
  static int _recursionStart(List<_GoFrame> frames) {
    final counts = <String, int>{};
    for (final f in frames) {
      counts[f.function] = (counts[f.function] ?? 0) + 1;
    }
    final outermost = frames.lastIndexWhere(
      (f) => counts[f.function]! >= 3 && !_isRuntime(f),
    );
    if (outermost < 1) return 0;
    final next = frames.lastIndexWhere(
      (f) => f.function == frames[outermost].function,
      outermost - 1,
    );
    return next < 0 ? 0 : next + 1;
  }
}

typedef _GoFrame = ({String function, String file, int line});
