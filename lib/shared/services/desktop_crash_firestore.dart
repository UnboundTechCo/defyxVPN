import 'dart:convert';
import 'dart:io';

import 'crash_frames.dart';

typedef CrashFirebaseResponse = ({int status, Map<String, dynamic> body});
typedef CrashFirebasePost = Future<CrashFirebaseResponse> Function(
  Uri uri, {
  required String body,
  required ContentType contentType,
  String? token,
});

enum CrashDelivery { accepted, invalidReport, retry }

class DesktopCrashFirebaseProject {
  const DesktopCrashFirebaseProject._(this.id, this.apiKey);

  final String id;
  final String apiKey;
  static const collection = 'desktopCrashReports';
  static final _projectId = RegExp(r'^[a-z][a-z0-9-]{4,28}[a-z0-9]$');

  static DesktopCrashFirebaseProject? fromConfig(
    String? projectId,
    String? apiKey,
  ) {
    final id = projectId?.trim();
    final key = apiKey?.trim();
    if (id == null || !_projectId.hasMatch(id) || key == null || key.isEmpty) {
      return null;
    }
    return DesktopCrashFirebaseProject._(id, key);
  }

  static String? refreshTokenKey(String? projectId) {
    final id = projectId?.trim();
    return id == null || !_projectId.hasMatch(id)
        ? null
        : 'desktop_crash_firestore_refresh_$id';
  }

  String get refreshStorageKey => refreshTokenKey(id)!;

  Uri get signUp => Uri.https(
    'identitytoolkit.googleapis.com',
    '/v1/accounts:signUp',
    {'key': apiKey},
  );

  Uri get refresh =>
      Uri.https('securetoken.googleapis.com', '/v1/token', {'key': apiKey});

  Uri createReport(String reportId) => Uri.https(
    'firestore.googleapis.com',
    '/v1/projects/$id/databases/(default)/documents/$collection',
    {'documentId': reportId},
  );
}

/// One anonymous diagnostic session. The refresh token stays in local secure
/// storage, and the report itself contains neither that token nor its UID.
class DesktopCrashFirestore {
  DesktopCrashFirestore({
    required this.project,
    required this.loadRefreshToken,
    required this.saveRefreshToken,
  });

  final DesktopCrashFirebaseProject project;
  final Future<String?> Function() loadRefreshToken;
  final Future<void> Function(String) saveRefreshToken;

  bool _loadedRefreshToken = false;
  String? _refreshToken;
  String? _idToken;
  DateTime? _expiresAt;

  Future<CrashDelivery> upload(
    String queuedJson, {
    required CrashFirebasePost post,
    required bool Function() sharing,
  }) async {
    final document = _reportDocument(queuedJson);
    if (document == null) return CrashDelivery.invalidReport;

    final uri = project.createReport(document.id);
    final body = jsonEncode({'fields': document.fields});
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await _authenticate(post, sharing);
      if (token == null || !sharing()) return CrashDelivery.retry;
      final response = await post(
        uri,
        body: body,
        contentType: ContentType.json,
        token: token,
      );
      final error = response.body['error'];
      final status = error is Map ? error['status'] : null;
      if (response.status == HttpStatus.ok ||
          (response.status == HttpStatus.conflict &&
              status == 'ALREADY_EXISTS')) {
        return CrashDelivery.accepted;
      }
      if (response.status != HttpStatus.unauthorized)
        return CrashDelivery.retry;
      _idToken = null;
    }
    return CrashDelivery.retry;
  }

  Future<String?> _authenticate(
    CrashFirebasePost post,
    bool Function() sharing,
  ) async {
    if (!sharing()) return null;
    final expiresAt = _expiresAt;
    if (_idToken != null &&
        expiresAt != null &&
        DateTime.now().add(const Duration(minutes: 1)).isBefore(expiresAt)) {
      return _idToken;
    }

    if (!_loadedRefreshToken) {
      _refreshToken = await loadRefreshToken();
      _loadedRefreshToken = true;
    }
    final refresh = _refreshToken;
    if (refresh != null && sharing()) {
      final response = await post(
        project.refresh,
        body: Uri(
          queryParameters: {
            'grant_type': 'refresh_token',
            'refresh_token': refresh,
          },
        ).query,
        contentType: ContentType('application', 'x-www-form-urlencoded'),
      );
      if (response.status == HttpStatus.ok) {
        return _remember(response.body, sharing, refreshing: true);
      }
      final error = response.body['error'];
      final code = error is Map ? error['message'] : null;
      if (!{
        'TOKEN_EXPIRED',
        'INVALID_REFRESH_TOKEN',
        'USER_NOT_FOUND',
      }.contains(code)) {
        return null;
      }
      _refreshToken = null;
    }
    if (!sharing()) return null;
    final response = await post(
      project.signUp,
      body: '{"returnSecureToken":true}',
      contentType: ContentType.json,
    );
    if (response.status != HttpStatus.ok) return null;
    return _remember(response.body, sharing);
  }

  Future<String?> _remember(
    Map<String, dynamic> body,
    bool Function() sharing, {
    bool refreshing = false,
  }) async {
    final id = body[refreshing ? 'id_token' : 'idToken'];
    final refresh = body[refreshing ? 'refresh_token' : 'refreshToken'];
    final seconds = int.tryParse(
      '${body[refreshing ? 'expires_in' : 'expiresIn']}',
    );
    if (!sharing() ||
        id is! String ||
        id.isEmpty ||
        refresh is! String ||
        refresh.isEmpty ||
        seconds == null ||
        seconds <= 0 ||
        seconds > 86400) {
      return null;
    }
    final previous = _refreshToken;
    _idToken = id;
    _refreshToken = refresh;
    _expiresAt = DateTime.now().add(Duration(seconds: seconds));
    if (previous != refresh) await saveRefreshToken(refresh);
    return sharing() ? id : null;
  }
}

final _reportId = RegExp(r'^[a-f0-9]{32}$');
final _appVersion = RegExp(r'^\d{1,5}\.\d{1,5}\.\d{1,5}(?:\+\d{1,10})?$');
final _coreVersion = RegExp(r'^r\d{1,5}\.\d{1,5}\.\d{1,5}$');
const _retention = Duration(days: 7);
const _clockSkew = Duration(days: 1);

({String id, Map<String, Object> fields})? _reportDocument(String json) {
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
