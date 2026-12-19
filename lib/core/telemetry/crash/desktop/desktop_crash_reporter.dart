import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_firebase_project.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_frames.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_ids.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_kinds.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_credentials.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_firestore.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_http.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_queue.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Queues sanitized Windows and Linux reports for delivery to Cloud Firestore.
class DesktopCrashReporter {
  DesktopCrashReporter._();

  static final instance = DesktopCrashReporter._();
  static const _retention = Duration(days: 7);
  static const _timeout = Duration(seconds: 12);
  static const _maxReports = 48;
  static const _maxNonFatalPerRun = 25;
  static final _validVersion = RegExp(
    r'^\d{1,5}\.\d{1,5}\.\d{1,5}(?:\+\d{1,10})?$',
  );

  bool _enabled = false;
  Timer? _timer;
  HttpClient? _client;
  DesktopCrashFirestore? _firestore;
  bool _flushing = false;
  int _nonFatalReports = 0;
  Future<void> _diskWork = Future<void>.value();

  static DesktopCrashFirebaseProject? get _project {
    if (kDebugMode || !(Platform.isWindows || Platform.isLinux)) return null;
    if (!dotenv.isInitialized) return null;
    return DesktopCrashFirebaseProject.fromConfig(
      dotenv.env['FIREBASE_PROJECT_ID'],
      dotenv.env['FIREBASE_DESKTOP_API_KEY'],
    );
  }

  static bool get isSupported => _project != null;

  Future<void> applyConsent({
    required bool enabled,
    required bool discard,
  }) async {
    final project = _project;
    _enabled = enabled && project != null;
    _timer?.cancel();
    _timer = null;
    if (enabled && project != null) {
      _firestore ??= createCrashTransport(
        project,
        onDisk: _onDisk,
        isCurrent: (transport) => _enabled && identical(_firestore, transport),
      );
      _timer = Timer.periodic(const Duration(minutes: 1), (_) => flush());
      unawaited(flush());
      return;
    }
    final client = _client;
    _client = null;
    _firestore = null;
    client?.close(force: true);
    if (discard) {
      final key = DesktopCrashFirebaseProject.refreshTokenKey(
        dotenv.isInitialized ? dotenv.env['FIREBASE_PROJECT_ID'] : null,
      );
      await _onDisk(() async {
        if (key != null && (Platform.isWindows || Platform.isLinux)) {
          await deleteCrashCredentials(key);
        }
        final directory = await crashQueueDirectory();
        if (await directory.exists()) await directory.delete(recursive: true);
      });
    }
  }

  /// True once the event has been written to the local delivery queue.
  Future<bool> enqueue({
    required CrashSource source,
    required CrashType type,
    required bool fatal,
    StackTrace? stack,
    String? id,
    DateTime? occurredAt,
  }) async {
    if (!_enabled) return false;
    var saved = false;
    await _onDisk(() async {
      if (!_enabled) return;
      if (!fatal && _nonFatalReports >= _maxNonFatalPerRun) return;
      final info = await PackageInfo.fromPlatform();
      final version = info.buildNumber.isEmpty
          ? info.version
          : '${info.version}+${info.buildNumber}';
      final core = await readCoreVersion();
      final eventId = id ?? newCrashReportId();
      final body = {
        'id': eventId,
        'platform': Platform.operatingSystem,
        'source': source.name,
        'type': type.wireName ?? type.name,
        'fatal': fatal,
        'app_version': _validVersion.hasMatch(version) ? version : '0.0.0',
        if (core != null) 'core_version': core,
        'occurred_at': (occurredAt ?? DateTime.now()).toUtc().toIso8601String(),
        'frames': CrashFrame.fromStack(
          stack,
        ).map((frame) => frame.toJson()).toList(),
      };
      final directory = await crashQueueDirectory();
      await directory.create(recursive: true);
      final file = File.fromUri(directory.uri.resolve('$eventId.json'));
      if (!await file.exists()) {
        final pending = File('${file.path}.tmp');
        await pending.writeAsString(jsonEncode(body), flush: true);
        await pending.rename(file.path);
        if (!fatal) _nonFatalReports++;
      }
      saved = true;
      final files = await pendingCrashReports(directory);
      for (final extra in files.skip(_maxReports)) {
        await extra.delete();
      }
    });
    if (saved) unawaited(flush());
    return saved;
  }

  Future<void> flush() async {
    final firestore = _firestore;
    if (!_enabled || _flushing || firestore == null) return;
    _flushing = true;
    final client = HttpClient()..connectionTimeout = _timeout;
    _client = client;
    bool sharing() => _enabled && identical(_client, client);
    try {
      final directory = await crashQueueDirectory();
      if (!await directory.exists()) return;
      for (final file in (await pendingCrashReports(directory)).reversed) {
        if (!sharing()) return;
        if (DateTime.now().difference(await file.lastModified()) > _retention) {
          await file.delete();
          continue;
        }
        final body = await file.readAsString();
        final delivery = await firestore.upload(
          body,
          sharing: sharing,
          post: (uri, {required body, required contentType, token}) =>
              postCrashRequest(
                client,
                uri,
                body,
                contentType,
                token,
                timeout: _timeout,
              ),
        );
        if (!sharing() || delivery == CrashDelivery.retry) return;
        if (await file.exists()) await file.delete();
      }
    } catch (_) {
      // Offline, throttled or otherwise temporarily unavailable. Keep the queue.
    } finally {
      client.close(force: true);
      _client = null;
      _flushing = false;
    }
  }

  Future<void> _onDisk(Future<void> Function() action) {
    _diskWork = _diskWork.then((_) async {
      try {
        await action();
      } catch (_) {
        AppLog.error('Could not update the desktop crash queue');
      }
    });
    return _diskWork;
  }
}
