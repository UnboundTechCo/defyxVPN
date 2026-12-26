import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_report_text.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_frames.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_ids.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_kinds.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_reporter.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash_reason.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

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
    CrashLogArchive.instance.useCacheDir(cacheDir);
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
          final id = newCrashReportId();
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
      AppLog.error('Could not read all pending crash reports');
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
      // The user can read it in Diagnostics & Experiments, sent or not.
      await CrashLogArchive.instance.keep(
        file,
        id: id,
        kind: CrashLogKind.of(recovered: recovered, tunnel: tunnelException),
        at: modified,
      );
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

      final report = recovered ? readPanicReport(text) : null;
      if (recovered && report == null) {
        await file.delete();
        return;
      }
      final trace = tunnelException
          ? null
          : GoTrace.parse(report?.stack ?? text);
      final stack = trace?.stackTrace ?? StackTrace.empty;
      final reason = recovered
          ? 'Go runtime panic recovered'
          : tunnelException
          ? 'The tunnel extension crashed in an earlier run'
          : 'DXcore crashed in an earlier run';
      final summary = trace == null
          ? tunnelCrashSummary(text)
          : recovered
          ? 'Go panic recovered'
          : 'Fatal Go crash: ${reportedGoReason(trace.summary)}';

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
        final coreVersion = await readCoreVersion();
        if (!TelemetryConsent.isGranted) return;
        if (tunnelException) {
          for (final frame in nativeTunnelFrames(text)) {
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
      AppLog.error('Could not accept a pending crash report');
    }
  }
}
