import 'dart:io';
import 'dart:math';

import 'package:defyx_vpn/core/telemetry/analytics/desktop_analytics_payload.dart';
import 'package:defyx_vpn/core/telemetry/analytics/measurement_transport.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Google Analytics for Windows and Linux, which have no Firebase Analytics or
/// Crashlytics SDK.
///
/// Events go over HTTPS to the Firebase project's Desktop web app's data
/// stream with the GA4 Measurement Protocol. Windows and Linux share it;
/// reports tell them apart by operating system. Errors are sent as `exception`
/// events. macOS has the Firebase SDKs and doesn't use this.
///
/// This class doesn't check consent: FirebaseAnalyticsService and
/// CrashReportingService only call it once the user has agreed, see
/// TelemetryConsent.
class DesktopAnalytics {
  DesktopAnalytics._();
  static final instance = DesktopAnalytics._();

  static const _clientIdKey = 'desktop_analytics_client_id';
  static const _sessionTimeout = Duration(minutes: 30);

  /// Stops an error loop from sending thousands of events.
  static const _maxExceptionsPerRun = 25;

  static String _env(String key) =>
      dotenv.isInitialized ? (dotenv.env[key] ?? '').trim() : '';

  static String get _measurementId => _env('FIREBASE_DESKTOP_MEASUREMENT_ID');
  static String get _apiSecret => _env('FIREBASE_DESKTOP_MP_API_SECRET');

  /// Whether this platform reports through here and the build has the
  /// stream's measurement ID and API secret.
  static bool get isSupported =>
      (Platform.isWindows || Platform.isLinux) &&
      _measurementId.isNotEmpty &&
      _apiSecret.isNotEmpty;

  Future<void>? _ready;
  String? _clientId;
  String? _userId;
  final Map<String, String> _userProperties = {};
  int? _sessionId;
  DateTime? _lastEventAt;
  int _exceptionsSent = 0;

  Future<void> logEvent(String name, [Map<String, Object>? parameters]) async {
    if (!isSupported) return;
    try {
      try {
        await (_ready ??= _init());
      } catch (_) {
        _ready = null; // Try again with the next event.
        rethrow;
      }
      final clientId = _clientId;
      if (clientId == null) return;
      final body = payload(
        clientId: clientId,
        sessionId: _currentSessionId(),
        name: name,
        parameters: parameters,
        userId: _userId,
        userProperties: _userProperties,
        device: _device,
      );
      await _send(body);
    } catch (e) {
      debugPrint('Desktop analytics error: $e');
    }
  }

  /// Sends an error as an `exception` event. Only the error's type and a
  /// shortened message go out, with IP addresses and the home folder removed.
  Future<void> logException(
    Object error, {
    String? reason,
    bool fatal = false,
  }) async {
    if (!isSupported || _exceptionsSent >= _maxExceptionsPerRun) return;
    _exceptionsSent++;
    await logEvent('exception', {
      'description': describeError(error, home: _homeDirectory),
      'error_type': error.runtimeType.toString(),
      if (reason != null) 'reason': reason,
      'fatal': fatal ? 1 : 0,
    });
  }

  void setUserId(String? userId) => _userId = userId;

  void setUserProperty(String name, String? value) {
    if (value == null) {
      _userProperties.remove(name);
    } else {
      _userProperties[name] = value;
    }
  }

  /// Forgets this install's analytics ID, so a later opt-in starts as a new
  /// user.
  Future<void> reset() async {
    _ready = null;
    _clientId = null;
    _userId = null;
    _sessionId = null;
    _lastEventAt = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_clientIdKey);
    } catch (e) {
      debugPrint('Failed to reset desktop analytics: $e');
    }
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    var clientId = prefs.getString(_clientIdKey);
    if (clientId == null) {
      // Same shape as the IDs gtag.js makes: random number, then first-seen
      // time in seconds.
      final random = Random.secure().nextInt(0x7fffffff);
      final seconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      clientId = '$random.$seconds';
      await prefs.setString(_clientIdKey, clientId);
    }
    _clientId = clientId;
    try {
      final info = await PackageInfo.fromPlatform();
      _userProperties.putIfAbsent('app_version', () => info.version);
    } catch (e) {
      debugPrint('Desktop analytics: no app version: $e');
    }
  }

  /// A new session starts after 30 minutes without events, as on the web.
  int _currentSessionId() {
    final now = DateTime.now();
    final last = _lastEventAt;
    if (_sessionId == null ||
        last == null ||
        now.difference(last) > _sessionTimeout) {
      _sessionId = now.millisecondsSinceEpoch ~/ 1000;
    }
    _lastEventAt = now;
    return _sessionId!;
  }

  Map<String, String> get _device => {
    'category': 'desktop',
    'operating_system': Platform.isWindows ? 'Windows' : 'Linux',
    'operating_system_version': osVersion(Platform.operatingSystemVersion),
    'language': Platform.localeName.split('.').first.replaceAll('_', '-'),
  };

  static String? get _homeDirectory => Platform.isWindows
      ? Platform.environment['USERPROFILE']
      : Platform.environment['HOME'];

  // Goes through AppTraffic, so while the VPN is up this leaves through it.
  Future<void> _send(Map<String, Object?> body) => MeasurementTransport.post(
    measurementId: _measurementId,
    apiSecret: _apiSecret,
    body: body,
  );

  /// The request body for one event; see [DesktopAnalyticsPayload.build].
  @visibleForTesting
  static Map<String, Object?> payload({
    required String clientId,
    required int sessionId,
    required String name,
    Map<String, Object>? parameters,
    String? userId,
    Map<String, String> userProperties = const {},
    Map<String, String> device = const {},
  }) => DesktopAnalyticsPayload.build(
    clientId: clientId,
    sessionId: sessionId,
    name: name,
    parameters: parameters,
    userId: userId,
    userProperties: userProperties,
    device: device,
  );

  @visibleForTesting
  static String describeError(Object error, {String? home}) =>
      DesktopAnalyticsPayload.describeError(error, home: home);

  @visibleForTesting
  static String osVersion(String raw) => DesktopAnalyticsPayload.osVersion(raw);
}
