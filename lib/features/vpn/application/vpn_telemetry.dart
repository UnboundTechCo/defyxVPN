import 'dart:convert';

import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';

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
    // The network of this attempt, kept on the device (R4) whatever the
    // analytics consent: it is not sent.
    final network = data['asn'];
    if (network != null) _vpn.networkMemory.noteNetwork(network);
    _vpn.analyticsService.logCoreData(title, data);
  }

  /// Logs a Go panic Android forwards. Android records it natively; the
  /// Apple app and extension leave reports in a shared spool instead.
  void handleCrashEvent(Map<dynamic, dynamic> crashData) {
    final functionName = crashData['functionName'] as String? ?? 'unknown';
    final errorMessage = crashData['errorMessage'] as String? ?? 'unknown';
    _vpn.log.addLog('[CRASH] Go panic in $functionName: $errorMessage');
  }
}
