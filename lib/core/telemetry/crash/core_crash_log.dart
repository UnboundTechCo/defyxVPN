import 'dart:io';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_file.dart';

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
    final text = await takeCrashFile(cacheDir, fileName);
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
