import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/shared/services/app_integrity.dart';
import 'package:defyx_vpn/shared/services/crash_frames.dart';
import 'package:defyx_vpn/shared/services/desktop_crash_reporter.dart';
import 'package:defyx_vpn/shared/services/desktop_error_logger.dart';
import 'package:defyx_vpn/shared/services/telemetry_consent.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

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

/// Reads reports from earlier runs and from the Apple packet tunnel. Each
/// input stays on disk until Crashlytics records it or the desktop spool
/// accepts it. The desktop spool owns network retries after that point.
class PreviousCrashReports {
  PreviousCrashReports._();

  static final instance = PreviousCrashReports._();
  static const _maxInputBytes = 512 * 1024;
  static const _retention = Duration(days: 7);
  static const _sources = {
    'dxcore-crash.log': 'dxcore-crash',
    'tunnel-exception.log': 'tunnel-exception',
  };
  static final _id = RegExp(r'^[a-f0-9]{32}$');

  String _cacheDir = '';
  Timer? _timer;
  bool _polling = false;

  Future<void> start(String cacheDir) async {
    _cacheDir = cacheDir;
    _timer?.cancel();
    if (cacheDir.isEmpty) return;
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => poll());
    await poll();
  }

  Future<void> poll() async {
    if (_cacheDir.isEmpty || _polling) return;
    _polling = true;
    try {
      final directory = Directory(_cacheDir);
      if (!await directory.exists()) return;
      final desktop = Platform.isWindows || Platform.isLinux;
      for (final entry in _sources.entries) {
        if (desktop && entry.key == 'tunnel-exception.log') continue;
        final source = File.fromUri(directory.uri.resolve(entry.key));
        if (await source.exists()) {
          final id = DesktopCrashReporter.newId();
          await source.rename(
            directory.uri.resolve('${entry.value}.$id.pending').toFilePath(),
          );
        }
      }

      await for (final file in directory.list(followLinks: false)) {
        if (file is! File) continue;
        final parts = file.uri.pathSegments.last.split('.');
        if (parts.length != 3 ||
            parts.last != 'pending' ||
            !_id.hasMatch(parts[1])) {
          continue;
        }
        if (!_sources.values.contains(parts.first)) continue;
        await _deliver(
          file,
          parts[1],
          tunnelException: parts.first == 'tunnel-exception',
        );
      }

      if (Platform.isIOS || Platform.isMacOS) {
        final panics = Directory.fromUri(directory.uri.resolve('go-panics/'));
        if (!await panics.exists()) return;
        await for (final file in panics.list(followLinks: false)) {
          if (file is! File) continue;
          final parts = file.uri.pathSegments.last.split('.');
          if (parts.length != 2 ||
              parts.last != 'json' ||
              !_id.hasMatch(parts.first)) {
            continue;
          }
          await _deliver(file, parts.first, recovered: true);
        }
      }
    } catch (_) {
      debugPrint('Could not read all pending crash reports');
    } finally {
      _polling = false;
    }
  }

  Future<void> _deliver(
    File file,
    String id, {
    bool recovered = false,
    bool tunnelException = false,
  }) async {
    try {
      final modified = await file.lastModified();
      if (!AppIntegrity.isOfficial ||
          (TelemetryConsent.isDecided && !TelemetryConsent.isGranted) ||
          DateTime.now().difference(modified) > _retention) {
        await file.delete();
        return;
      }
      if (!TelemetryConsent.isGranted) return;

      final reader = await file.open();
      final bytes = await (() async {
        try {
          return await reader.read(_maxInputBytes);
        } finally {
          await reader.close();
        }
      })();
      final text = utf8.decode(bytes, allowMalformed: true).trimRight();
      if (text.isEmpty) {
        await file.delete();
        return;
      }

      final report = recovered ? _readPanic(text) : null;
      if (recovered && report == null) {
        await file.delete();
        return;
      }
      final stack = tunnelException
          ? StackTrace.empty
          : GoTrace.parse(report?.stack ?? text).stackTrace;
      final reason = recovered
          ? 'Go runtime panic recovered'
          : tunnelException
          ? 'The tunnel extension crashed in an earlier run'
          : 'DXcore crashed in an earlier run';
      final summary = tunnelException
          ? _tunnelSummary(text)
          : recovered
          ? 'Go panic recovered'
          : 'Fatal Go crash';

      if (!TelemetryConsent.isGranted) return;
      if (Platform.isWindows || Platform.isLinux) {
        final saved = await DesktopCrashReporter.instance.enqueue(
          id: id,
          occurredAt: modified,
          source: CrashSource.dxcore,
          type: CrashType.goFatal,
          fatal: true,
          stack: stack,
        );
        if (!saved) return;
        await DesktopErrorLogger().logError(reason, text);
      } else {
        final crashlytics = FirebaseCrashlytics.instance;
        final coreVersion = await DesktopCrashReporter.readCoreVersion();
        if (!TelemetryConsent.isGranted) return;
        if (tunnelException) {
          for (final frame in _nativeTunnelFrames(text)) {
            await crashlytics.log(frame);
          }
        }
        if (!TelemetryConsent.isGranted) return;
        await crashlytics.recordError(
          GoCrash(summary),
          CrashFrame.sanitizedStack(stack),
          reason: reason,
          fatal: !recovered,
          information: [
            'report_id: $id',
            'process: ${tunnelException || report?.fromTunnel == true ? 'tunnel' : 'dxcore'}',
            if (coreVersion != null) 'dxcore_version: $coreVersion',
          ],
        );
      }
      await file.delete();
    } catch (_) {
      debugPrint('Could not accept a pending crash report');
    }
  }

  ({String stack, bool fromTunnel})? _readPanic(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic> ||
          decoded['stackTrace'] is! String) {
        return null;
      }
      return (
        stack: decoded['stackTrace'] as String,
        fromTunnel: decoded['source'] == 'tunnel',
      );
    } on FormatException {
      return null;
    }
  }

  String _tunnelSummary(String text) {
    final signal = RegExp(r'^(SIGTRAP|SIGILL|SIGABRT):').firstMatch(text)?[1];
    return signal == null
        ? 'Tunnel extension exception'
        : 'Tunnel extension exception ($signal)';
  }

  Iterable<String> _nativeTunnelFrames(String text) {
    // Keep image names, symbols, and addresses for dSYM symbolication. The
    // exception reason and arbitrary text in the dump stay on the device.
    final frame = RegExp(
      r'^\s*\d{1,3}\s+[\w.-]{1,80}\s+0x[0-9a-f]{6,16}\s+'
      r'[\w.$<>-]{1,140}\s+\+\s+\d{1,12}$',
    );
    return text.split('\n').where(frame.hasMatch).take(24);
  }
}
