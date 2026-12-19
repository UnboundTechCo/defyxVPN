import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_firebase_project.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_report_document.dart';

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
    final document = crashReportDocument(queuedJson);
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
      if (response.status != HttpStatus.unauthorized) {
        return CrashDelivery.retry;
      }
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
