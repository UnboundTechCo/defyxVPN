import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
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

/// DXcore sends Go's crash output (an unrecovered panic, a fatal runtime
/// error) to `dxcore-crash.tmp` in its cache directory, and its next
/// SetCacheDir moves a non-empty one to `dxcore-crash.log`. The process is
/// gone by then, so nothing else reports these: this reads the file once
/// the next run has set the cache directory, reports it and deletes it.
///
/// On iOS and macOS the tunnel extension shares the directory, so its Go
/// crashes come through here too.
class CoreCrashLog {
  CoreCrashLog._();

  static const fileName = 'dxcore-crash.log';

  // Crashlytics keeps the last 64 KB of log lines with a report.
  static const _maxLogChars = 60000;

  static Future<void> reportPrevious(String cacheDir) async {
    final text = await _take(cacheDir, fileName);
    if (text == null) return;

    final trace = GoTrace.parse(text);
    const reason = 'DXcore crashed in an earlier run';
    final tail = text.length > _maxLogChars
        ? text.substring(text.length - _maxLogChars)
        : text;

    if (Platform.isWindows || Platform.isLinux) {
      await DesktopErrorLogger().logError(reason, text);
      await CrashReportingService().recordError(
        GoCrash(trace.summary),
        trace.stackTrace,
        reason: reason,
        fatal: true,
      );
      return;
    }

    // Straight to Crashlytics, like the uncaught errors in main.dart: before
    // the user's choice it stays on the device, and is deleted if they
    // decline (TelemetryConsent).
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.log('DXcore crash output:\n$tail');
      await crashlytics.recordError(
        GoCrash(trace.summary),
        trace.stackTrace,
        reason: reason,
        fatal: true,
      );
    } catch (e) {
      debugPrint('Failed to report the DXcore crash: $e');
    }
  }
}

/// An uncaught Objective-C exception in the iOS/macOS tunnel extension,
/// which has no Crashlytics. TunnelCrashRecorder (PacketTunnelProvider.swift)
/// writes it to the app group's directory, shared with the app; this reports
/// it on the app's next start, like [CoreCrashLog].
class TunnelCrashLog {
  TunnelCrashLog._();

  static const fileName = 'tunnel-exception.log';

  static Future<void> reportPrevious(String cacheDir) async {
    if (!Platform.isIOS && !Platform.isMacOS) return;
    final text = await _take(cacheDir, fileName);
    if (text == null) return;
    final summary = text.split('\n').first;
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.log('Tunnel extension exception:\n$text');
      await crashlytics.recordError(
        TunnelCrash(summary),
        StackTrace.empty,
        reason: 'The tunnel extension crashed in an earlier run',
        fatal: true,
      );
    } catch (e) {
      debugPrint('Failed to report the tunnel extension crash: $e');
    }
  }
}

/// An uncaught exception of the tunnel extension; see [TunnelCrashLog].
class TunnelCrash implements Exception {
  TunnelCrash(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads and deletes a crash file left by an earlier run, so it is reported
/// once. Null when there is none.
Future<String?> _take(String cacheDir, String fileName) async {
  if (cacheDir.isEmpty) return null;
  final file = File('$cacheDir/$fileName');
  try {
    if (!await file.exists()) return null;
    final text = (await file.readAsString()).trim();
    await file.delete();
    return text.isEmpty ? null : text;
  } catch (e) {
    debugPrint('Failed to read $fileName: $e');
    return null;
  }
}
