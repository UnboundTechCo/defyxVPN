import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:defyx_vpn/shared/services/crash_frames.dart';
import 'package:defyx_vpn/shared/services/desktop_crash_endpoint.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

enum CrashSource { app, dxcore, tunnel }

enum CrashType {
  exception,
  goFatal('go_fatal'),
  tunnelExit('tunnel_exit');

  const CrashType([this.wireName]);
  final String? wireName;
}

/// Windows and Linux send sanitized events to the Firebase HTTPS function.
/// A 204 acknowledges Cloud Logging acceptance.
class DesktopCrashReporter {
  DesktopCrashReporter._();

  static final instance = DesktopCrashReporter._();
  static const _retention = Duration(days: 7);
  static const _timeout = Duration(seconds: 12);
  static const _maxReports = 48;
  static const _maxNonFatalPerRun = 25;
  static final _validFile = RegExp(r'^[a-f0-9]{32}\.json$');
  static final _validVersion = RegExp(
    r'^\d{1,5}\.\d{1,5}\.\d{1,5}(?:\+\d{1,10})?$',
  );
  static final _coreTag = RegExp(
    r'^tag=(r\d{1,5}\.\d{1,5}\.\d{1,5})$',
    multiLine: true,
  );

  bool _enabled = false;
  Timer? _timer;
  HttpClient? _client;
  bool _flushing = false;
  int _nonFatalReports = 0;
  Future<void> _diskWork = Future<void>.value();

  static Uri? get _endpoint {
    if (kDebugMode || !(Platform.isWindows || Platform.isLinux)) return null;
    if (!dotenv.isInitialized) return null;
    return desktopCrashEndpoint(dotenv.env['FIREBASE_PROJECT_ID']);
  }

  static bool get isSupported => _endpoint != null;

  static String newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  static Future<String?> readCoreVersion() async {
    try {
      final lock = await rootBundle.loadString('.github/dxcore.lock');
      return _coreTag.firstMatch(lock)?[1];
    } catch (_) {
      return null;
    }
  }

  Future<void> applyConsent({
    required bool enabled,
    required bool discard,
  }) async {
    _enabled = enabled && isSupported;
    _timer?.cancel();
    _timer = null;
    if (_enabled) {
      _timer = Timer.periodic(const Duration(minutes: 1), (_) => flush());
      unawaited(flush());
      return;
    }
    _client?.close(force: true);
    if (discard) {
      await _onDisk(() async {
        final directory = await _queue();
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
      final eventId = id ?? newId();
      final body = {
        'id': eventId,
        'platform': Platform.operatingSystem,
        'source': source.name,
        'type': type.wireName ?? type.name,
        'fatal': fatal,
        'app_version': _validVersion.hasMatch(version) ? version : '0.0.0',
        if (core != null) 'core_version': core,
        'occurred_at': (occurredAt ?? DateTime.now()).toUtc().toIso8601String(),
        'frames': CrashFrame.fromStack(stack)
            .map((frame) => frame.toJson())
            .toList(),
      };
      final directory = await _queue();
      await directory.create(recursive: true);
      final file = File.fromUri(directory.uri.resolve('$eventId.json'));
      if (!await file.exists()) {
        final pending = File('${file.path}.tmp');
        await pending.writeAsString(jsonEncode(body), flush: true);
        await pending.rename(file.path);
        if (!fatal) _nonFatalReports++;
      }
      saved = true;
      final files = await _pending(directory);
      for (final extra in files.skip(_maxReports)) {
        await extra.delete();
      }
    });
    if (saved) unawaited(flush());
    return saved;
  }

  Future<void> flush() async {
    final endpoint = _endpoint;
    if (!_enabled || _flushing || endpoint == null) return;
    _flushing = true;
    final client = HttpClient()..connectionTimeout = _timeout;
    _client = client;
    try {
      final directory = await _queue();
      if (!await directory.exists()) return;
      for (final file in (await _pending(directory)).reversed) {
        if (!_enabled) return;
        if (DateTime.now().difference(await file.lastModified()) > _retention) {
          await file.delete();
          continue;
        }
        final body = await file.readAsString();
        if (!_enabled) return;
        final request = await client.postUrl(endpoint).timeout(_timeout);
        request.followRedirects = false;
        request.headers.contentType = ContentType.json;
        request.write(body);
        final response = await request.close().timeout(_timeout);
        final status = response.statusCode;
        await response.drain<void>().timeout(_timeout);
        if (status != HttpStatus.noContent &&
            status != HttpStatus.badRequest &&
            status != HttpStatus.requestEntityTooLarge) {
          return;
        }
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

  Future<Directory> _queue() async {
    final support = await getApplicationSupportDirectory();
    return Directory.fromUri(support.uri.resolve('desktop-crashes/'));
  }

  Future<List<File>> _pending(Directory directory) async {
    final files = <({File file, DateTime modified})>[];
    await for (final entry in directory.list(followLinks: false)) {
      if (entry is File && _validFile.hasMatch(entry.uri.pathSegments.last)) {
        try {
          files.add((file: entry, modified: await entry.lastModified()));
        } on FileSystemException {
          // A concurrent flush may have already acknowledged it.
        }
      }
    }
    files.sort((a, b) => b.modified.compareTo(a.modified));
    return files.map((item) => item.file).toList();
  }

  Future<void> _onDisk(Future<void> Function() action) {
    _diskWork = _diskWork.then((_) async {
      try {
        await action();
      } catch (_) {
        debugPrint('Could not update the desktop crash queue');
      }
    });
    return _diskWork;
  }
}
