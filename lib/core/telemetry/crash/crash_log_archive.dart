import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_report_text.dart';

/// What crashed.
enum CrashLogKind {
  /// The core's Go runtime ended the process.
  core('core'),

  /// The iOS or macOS tunnel extension crashed.
  tunnel('tunnel'),

  /// The core recovered from a panic and kept running.
  recovered('recovered');

  const CrashLogKind(this.fileName);

  /// How the kind is written in a kept file's name.
  final String fileName;

  static CrashLogKind of({required bool recovered, required bool tunnel}) {
    if (recovered) return CrashLogKind.recovered;
    return tunnel ? CrashLogKind.tunnel : CrashLogKind.core;
  }
}

/// One crash kept on the device.
typedef CrashLog = ({CrashLogKind kind, DateTime at, String text});

/// Keeps the crashes of earlier runs on the device, for the user to read in
/// Settings › Diagnostics & Experiments. Reports leave the device only as
/// PreviousCrashReports sends them, and are deleted once sent or while
/// sharing is off; this copy never leaves the device, and only the newest
/// [keptCrashes] of the last [keptFor] stay.
class CrashLogArchive {
  CrashLogArchive();

  /// The one PreviousCrashReports keeps crashes in.
  static final instance = CrashLogArchive();
  static const keptCrashes = 10;
  static const keptFor = Duration(days: 30);
  static const _maxBytes = 256 * 1024;

  Directory? _folder;

  /// Keeps crashes in a folder of the core's cache directory; none while
  /// [cacheDir] is empty.
  void useCacheDir(String cacheDir) {
    _folder = cacheDir.isEmpty
        ? null
        : Directory.fromUri(Directory(cacheDir).uri.resolve('crash-logs/'));
  }

  /// Keeps the crash in [source], reported as [id], that happened [at],
  /// unless it is kept already.
  Future<void> keep(
    File source, {
    required String id,
    required CrashLogKind kind,
    required DateTime at,
  }) async {
    final folder = _folder;
    if (folder == null) return;
    try {
      final kept = File.fromUri(
        folder.uri.resolve(
          '${at.millisecondsSinceEpoch}.${kind.fileName}.$id.log',
        ),
      );
      if (await kept.exists()) return;
      final text = await _readText(source, kind);
      if (text.isEmpty) return;
      await folder.create(recursive: true);
      await kept.writeAsString(text, flush: true);
      await _prune(folder);
    } catch (_) {
      AppLog.error('Could not keep a crash log on the device');
    }
  }

  /// The kept crashes, newest first.
  Future<List<CrashLog>> crashes() async {
    final folder = _folder;
    if (folder == null || !await folder.exists()) return const [];
    final logs = <CrashLog>[];
    for (final (file, kind, at) in await _keptFiles(folder)) {
      logs.add((kind: kind, at: at, text: await file.readAsString()));
    }
    return logs;
  }

  /// Deletes every kept crash.
  Future<void> clear() async {
    final folder = _folder;
    if (folder != null && await folder.exists()) {
      await folder.delete(recursive: true);
    }
  }

  Future<String> _readText(File source, CrashLogKind kind) async {
    final reader = await source.open();
    final List<int> bytes;
    try {
      bytes = await reader.read(_maxBytes);
    } finally {
      await reader.close();
    }
    final text = utf8.decode(bytes, allowMalformed: true).trimRight();
    if (kind != CrashLogKind.recovered) return text;
    return readPanicReport(text)?.stack.trimRight() ?? text;
  }

  Future<void> _prune(Directory folder) async {
    final oldest = DateTime.now().subtract(keptFor);
    final files = await _keptFiles(folder);
    for (final (index, (file, _, at)) in files.indexed) {
      if (index >= keptCrashes || at.isBefore(oldest)) await file.delete();
    }
  }

  /// The kept files with what they hold, newest first.
  Future<List<(File, CrashLogKind, DateTime)>> _keptFiles(
    Directory folder,
  ) async {
    final kept = <(File, CrashLogKind, DateTime)>[];
    await for (final entry in folder.list(followLinks: false)) {
      if (entry is! File) continue;
      final parts = entry.uri.pathSegments.last.split('.');
      if (parts.length != 4 || parts.last != 'log') continue;
      final millis = int.tryParse(parts[0]);
      final kind = CrashLogKind.values
          .where((kind) => kind.fileName == parts[1])
          .firstOrNull;
      if (millis == null || kind == null) continue;
      kept.add((entry, kind, DateTime.fromMillisecondsSinceEpoch(millis)));
    }
    kept.sort((a, b) => b.$3.compareTo(a.$3));
    return kept;
  }
}
