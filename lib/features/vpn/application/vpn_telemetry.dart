import 'dart:convert';

import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:flutter/foundation.dart';

/// The title and fields of a "Data: Firebase {json}" core message.
(String, Map<String, String>) coreFirebaseEvent(String message) {
  Map<String, dynamic> jsonData = jsonDecode(message);
  final title = jsonData["title"] ?? "Unknown";
  jsonData.remove("title");
  final Map<String, String> stringMap = jsonData.map(
    (key, value) => MapEntry(key, value.toString()),
  );
  return (title as String, stringMap);
}

/// Lets one token-expired signal through per [window]: the native engine
/// can emit it repeatedly for one real expiry.
class TokenExpiryDebounce {
  TokenExpiryDebounce({this.window = const Duration(seconds: 5)});

  final Duration window;
  DateTime? _lastAt;

  bool shouldHandle(DateTime now) {
    if (_lastAt == null || now.difference(_lastAt!) > window) {
      _lastAt = now;
      return true;
    }
    return false;
  }
}

/// Forwards what the core reports for analytics and crash reporting.
class VpnTelemetry {
  VpnTelemetry(this._vpn);

  final VpnContext _vpn;

  void sendCoreFirebaseMessage(String message) {
    final (title, data) = coreFirebaseEvent(message);
    _vpn.analyticsService.logCoreData(title, data);
  }

  void handleCrashEvent(Map<dynamic, dynamic> crashData) {
    try {
      final functionName = crashData['functionName'] as String? ?? 'unknown';
      final errorMessage = crashData['errorMessage'] as String? ?? 'unknown';
      final stackTrace = crashData['stackTrace'] as String? ?? '';
      final platform = crashData['platform'] as String? ?? 'unknown';

      // Log the crash
      _vpn.log.addLog('[CRASH] Go panic in $functionName: $errorMessage');

      // Android records it natively (also while no UI is attached).
      if (crashData['recorded'] == true) return;

      // Context first: keys set after recording only reach the next report.
      final crashReportingService = _vpn.crashReportingService;
      final vpnState = _vpn.status.toString();
      final currentGroup = _vpn.groupName;
      crashReportingService.setCustomKey('vpn_state', vpnState);
      if (currentGroup != null) {
        crashReportingService.setCustomKey('vpn_group', currentGroup);
      }
      crashReportingService.setCustomKey('crash_platform', platform);

      crashReportingService.recordGoPanic(
        functionName,
        errorMessage,
        stackTrace,
      );

      debugPrint(
        'Go panic reported to Crashlytics: $functionName - $errorMessage',
      );
    } catch (e) {
      debugPrint('Error handling crash event: $e');
    }
  }
}
