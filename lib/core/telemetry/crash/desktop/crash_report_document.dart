import 'dart:convert';

import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_frames.dart';

final _reportId = RegExp(r'^[a-f0-9]{32}$');
final _appVersion = RegExp(r'^\d{1,5}\.\d{1,5}\.\d{1,5}(?:\+\d{1,10})?$');
final _coreVersion = RegExp(r'^r\d{1,5}\.\d{1,5}\.\d{1,5}$');
const _retention = Duration(days: 7);
const _clockSkew = Duration(days: 1);

/// The Firestore document for a queued report, or null when the report is
/// malformed, too old or would carry more than the intake accepts.
({String id, Map<String, Object> fields})? crashReportDocument(String json) {
  final dynamic report;
  try {
    report = jsonDecode(json);
  } on FormatException {
    return null;
  }
  if (report is! Map<String, dynamic>) return null;
  final id = report['id'];
  final platform = report['platform'];
  final source = report['source'];
  final type = report['type'];
  final fatal = report['fatal'];
  final version = report['app_version'];
  final core = report['core_version'];
  final occurredAt = DateTime.tryParse('${report['occurred_at']}')?.toUtc();
  final queuedFrames = report['frames'];
  final now = DateTime.now().toUtc();
  if (id is! String ||
      !_reportId.hasMatch(id) ||
      !{'linux', 'windows'}.contains(platform) ||
      !{'app', 'dxcore', 'tunnel'}.contains(source) ||
      !{'exception', 'go_panic', 'go_fatal', 'tunnel_exit'}.contains(type) ||
      fatal is! bool ||
      version is! String ||
      !_appVersion.hasMatch(version) ||
      (core != null && (core is! String || !_coreVersion.hasMatch(core))) ||
      occurredAt == null ||
      occurredAt.isBefore(now.subtract(_retention)) ||
      occurredAt.isAfter(now.add(_clockSkew)) ||
      queuedFrames is! List ||
      queuedFrames.length > 32) {
    return null;
  }
  final frames = <String>[];
  for (final item in queuedFrames) {
    final frame = CrashFrame.fromJson(item);
    if (frame == null) return null;
    frames.add('${frame.symbol} ${frame.file}:${frame.line}');
  }
  return (
    id: id,
    fields: {
      'id': {'stringValue': id},
      'platform': {'stringValue': platform},
      'source': {'stringValue': source},
      'type': {'stringValue': type},
      'fatal': {'booleanValue': fatal},
      'app_version': {'stringValue': version},
      if (core != null) 'core_version': {'stringValue': core},
      'occurred_at': {'timestampValue': occurredAt.toIso8601String()},
      'frames': {'stringValue': frames.join('\n')},
    },
  );
}
