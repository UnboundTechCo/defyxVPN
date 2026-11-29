import 'dart:io';

import 'package:defyx_vpn/shared/services/desktop_analytics.dart';
import 'package:defyx_vpn/shared/services/go_crash.dart';
import 'package:defyx_vpn/shared/services/telemetry_consent.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crash reports: Crashlytics on Android, iOS and macOS. Windows and Linux
/// have no Crashlytics, so errors go to analytics as `exception` events
/// through DesktopAnalytics, and to the local log (see DesktopErrorLogger).
class CrashReportingService {
  CrashReportingService._internal();
  static final CrashReportingService _instance =
      CrashReportingService._internal();
  factory CrashReportingService() => _instance;

  FirebaseCrashlytics? _crashlytics;

  bool get _isDesktopPlatform => Platform.isWindows || Platform.isLinux;

  // Null until the user agrees to share crash reports. Uncaught crashes are
  // still kept on the device by the handlers in main.dart, see
  // TelemetryConsent.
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
  }) async {
    if (_isDesktopPlatform) {
      debugPrint('Crash report (desktop): $exception');
      await _recordDesktopException(exception, reason: reason, fatal: fatal);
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
      debugPrint('Failed to record error to Crashlytics: $e');
    }
  }

  /// Record a fatal error (same as recordError with fatal=true)
  Future<void> recordFatalError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
  }) async {
    return recordError(
      exception,
      stack,
      reason: reason,
      fatal: true,
    );
  }

  /// Record a Flutter error (from FlutterErrorDetails)
  Future<void> recordFlutterFatalError(FlutterErrorDetails errorDetails) async {
    if (_isDesktopPlatform) {
      debugPrint('Flutter error (desktop): ${errorDetails.exception}');
      await _recordDesktopException(errorDetails.exception, fatal: true);
      return;
    }

    try {
      await _crashlyticsInstance?.recordFlutterFatalError(errorDetails);
    } catch (e) {
      debugPrint('Failed to record Flutter error to Crashlytics: $e');
    }
  }

  /// Set a custom key-value pair for debugging context
  Future<void> setCustomKey(String key, Object value) async {
    if (_isDesktopPlatform) return;

    try {
      await _crashlyticsInstance?.setCustomKey(key, value);
    } catch (e) {
      debugPrint('Failed to set custom key in Crashlytics: $e');
    }
  }

  /// Set user identifier for crash reports
  Future<void> setUserId(String userId) async {
    if (_isDesktopPlatform) return;

    try {
      await _crashlyticsInstance?.setUserIdentifier(userId);
    } catch (e) {
      debugPrint('Failed to set user ID in Crashlytics: $e');
    }
  }

  /// Log a message to Crashlytics (appears in crash reports as breadcrumb)
  Future<void> log(String message) async {
    if (_isDesktopPlatform) {
      debugPrint('Crash log (desktop): $message');
      return;
    }

    try {
      await _crashlyticsInstance?.log(message);
    } catch (e) {
      debugPrint('Failed to log to Crashlytics: $e');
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
      debugPrint('Failed to record VPN error to Crashlytics: $e');
    }
  }

  /// Record Go panic from native crash callback
  Future<void> recordGoPanic(
    String functionName,
    String errorMessage,
    String stackTrace,
  ) async {
    try {
      await setCustomKey('go_panic_function', functionName);
      await log('Go panic in $functionName: $errorMessage');

      // With the Go frames as frames, so each panic site is its own issue.
      final trace = GoTrace.parse(
        stackTrace,
        fallbackSummary: 'Go panic in $functionName: $errorMessage',
      );
      // Record as non-fatal since we recovered from it
      await recordError(
        GoCrash(trace.summary),
        trace.stackTrace,
        reason: 'Go runtime panic recovered',
        fatal: false,
      );
    } catch (e) {
      debugPrint('Failed to record Go panic to Crashlytics: $e');
    }
  }

  Future<void> _recordDesktopException(
    Object? exception, {
    String? reason,
    bool fatal = false,
  }) async {
    if (exception == null || !TelemetryConsent.isGranted) return;
    await DesktopAnalytics.instance.logException(
      exception,
      reason: reason,
      fatal: fatal,
    );
  }
}
