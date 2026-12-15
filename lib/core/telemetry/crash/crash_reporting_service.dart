import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_kinds.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_reporter.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crashlytics on Android and Apple systems, and a Firebase HTTPS function
/// on Windows and Linux.
class CrashReportingService {
  CrashReportingService._internal();
  static final CrashReportingService _instance =
      CrashReportingService._internal();
  factory CrashReportingService() => _instance;

  FirebaseCrashlytics? _crashlytics;

  bool get _isDesktopPlatform => Platform.isWindows || Platform.isLinux;

  // Null while the user has crash reports turned off (TelemetryConsent).
  FirebaseCrashlytics? get _crashlyticsInstance {
    if (_isDesktopPlatform || !TelemetryConsent.isGranted) return null;
    _crashlytics ??= FirebaseCrashlytics.instance;
    return _crashlytics;
  }

  /// Record a non-fatal error
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
    Iterable<Object> information = const [],
    CrashSource source = CrashSource.app,
    CrashType type = CrashType.exception,
  }) async {
    if (_isDesktopPlatform) {
      AppLog.error('Crash report (desktop): $exception');
      if (exception != null) {
        await DesktopCrashReporter.instance.enqueue(
          source: source,
          type: type,
          fatal: fatal,
          stack: stack,
        );
      }
      return;
    }

    try {
      await _crashlyticsInstance?.recordError(
        exception,
        stack,
        reason: reason,
        fatal: fatal,
        information: information,
      );
    } catch (e) {
      AppLog.error('Failed to record error to Crashlytics: $e');
    }
  }

  /// Record a fatal error (same as recordError with fatal=true)
  Future<void> recordFatalError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
  }) async {
    return recordError(exception, stack, reason: reason, fatal: true);
  }

  /// Record a Flutter error (from FlutterErrorDetails)
  Future<void> recordFlutterFatalError(FlutterErrorDetails errorDetails) async {
    if (_isDesktopPlatform) {
      AppLog.error('Flutter error (desktop): ${errorDetails.exception}');
      await recordError(
        errorDetails.exception,
        errorDetails.stack,
        fatal: true,
      );
      return;
    }

    try {
      await _crashlyticsInstance?.recordFlutterFatalError(errorDetails);
    } catch (e) {
      AppLog.error('Failed to record Flutter error to Crashlytics: $e');
    }
  }

  /// Set a custom key-value pair for debugging context
  Future<void> setCustomKey(String key, Object value) async {
    if (_isDesktopPlatform) return;

    try {
      await _crashlyticsInstance?.setCustomKey(key, value);
    } catch (e) {
      AppLog.error('Failed to set custom key in Crashlytics: $e');
    }
  }

  /// Set user identifier for crash reports
  Future<void> setUserId(String userId) async {
    if (_isDesktopPlatform) return;

    try {
      await _crashlyticsInstance?.setUserIdentifier(userId);
    } catch (e) {
      AppLog.error('Failed to set user ID in Crashlytics: $e');
    }
  }

  /// Log a message to Crashlytics (appears in crash reports as breadcrumb)
  Future<void> log(String message) async {
    if (_isDesktopPlatform) {
      AppLog.error('Crash log (desktop): $message');
      return;
    }

    try {
      await _crashlyticsInstance?.log(message);
    } catch (e) {
      AppLog.error('Failed to log to Crashlytics: $e');
    }
  }

  /// Record VPN-specific error with context
  Future<void> recordVpnError(
    dynamic exception,
    StackTrace? stack, {
    String? vpnState,
    String? server,
    String? protocol,
    String? connectionMethod,
  }) async {
    try {
      // Set VPN context as custom keys
      if (vpnState != null) await setCustomKey('vpn_state', vpnState);
      if (server != null) await setCustomKey('vpn_server', server);
      if (protocol != null) await setCustomKey('vpn_protocol', protocol);
      if (connectionMethod != null) {
        await setCustomKey('vpn_connection_method', connectionMethod);
      }

      // Record the error
      await recordError(
        exception,
        stack,
        reason: 'VPN operation error',
        fatal: false,
      );
    } catch (e) {
      AppLog.error('Failed to record VPN error to Crashlytics: $e');
    }
  }
}
