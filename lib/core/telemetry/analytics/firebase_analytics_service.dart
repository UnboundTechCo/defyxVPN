import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/analytics/desktop_analytics.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Usage statistics: the Firebase Analytics SDK on Android, iOS and macOS,
/// DesktopAnalytics on Windows and Linux, which have no SDK.
///
/// A connection method in an event goes by its name in ReportedMethods: the
/// title of a Premium or Market method is the user's plan or seller.
class FirebaseAnalyticsService {
  FirebaseAnalyticsService._internal();
  static final FirebaseAnalyticsService _instance =
      FirebaseAnalyticsService._internal();
  factory FirebaseAnalyticsService() => _instance;

  FirebaseAnalytics? _analytics;

  bool get _usesDesktopAnalytics => Platform.isWindows || Platform.isLinux;

  // Null while the user has usage statistics turned off (TelemetryConsent),
  // so no event is even handed to Firebase then.
  FirebaseAnalytics? get _analyticsInstance {
    if (_usesDesktopAnalytics || !TelemetryConsent.isGranted) return null;
    _analytics ??= FirebaseAnalytics.instance;
    return _analytics;
  }

  FirebaseAnalyticsObserver getAnalyticsObserver() {
    if (_usesDesktopAnalytics) {
      throw UnsupportedError(
        'Firebase Analytics is not supported on Windows and Linux',
      );
    }
    // Collection itself is off until consent, see TelemetryConsent.
    return FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);
  }

  Future<void> _log(String name, [Map<String, Object>? parameters]) async {
    try {
      if (_usesDesktopAnalytics) {
        if (TelemetryConsent.isGranted) {
          await DesktopAnalytics.instance.logEvent(name, parameters);
        }
        return;
      }
      await _analyticsInstance?.logEvent(name: name, parameters: parameters);
    } catch (e) {
      AppLog.error('Analytics error: $e');
    }
  }

  Future<void> logVpnConnectAttempt(String connectionMethod) =>
      _log('vpn_connect_attempt', {'connection_method': connectionMethod});

  /// [trigger]: `attempt` (ends a `vpn_connect_attempt`), a move while
  /// connected (`next_config`, `previous_config`, `next_group`,
  /// `previous_group`) or `reconnect` (no attempt pending). See
  /// ConnectAttempt.
  Future<void> logVpnConnected(
    String connectionMethod,
    String? server,
    int durationSeconds, {
    required String trigger,
  }) => _log('vpn_connected', {
    'connection_method': connectionMethod,
    'connection_duration_seconds': durationSeconds,
    'trigger': trigger,
    if (server != null) 'server': server,
  });

  /// [reason] says how the attempt ended: `core_failed` (the only reason earlier
  /// versions logged), `user_stopped`, `app_stopped`, `cancelled`, `stopped`,
  /// `service_destroyed`, `tunnel_failed`, `start_error` or `superseded`.
  Future<void> logVpnConnectionFailed(
    String connectionMethod,
    String? server,
    int durationSeconds, {
    required String reason,
    required String trigger,
  }) => _log('vpn_connection_failed', {
    'connection_method': connectionMethod,
    'attempt_duration_seconds': durationSeconds,
    'reason': reason,
    'trigger': trigger,
    if (server != null) 'server': server,
  });

  Future<void> logVpnDisconnected() => _log('vpn_disconnected');

  /// The user's answer to "How's this connection?" for the configuration
  /// labelled [connectionMethod].
  Future<void> logConfigFeedback(
    String connectionMethod, {
    required bool liked,
  }) => _log('config_feedback', {
    'connection_method': connectionMethod,
    'liked': liked ? 'yes' : 'no',
  });

  Future<void> logConnectionMethodChanged(String newMethod) =>
      _log('connection_method_changed', {'method': newMethod});

  Future<void> logServerSelected(String serverName) =>
      _log('server_selected', {'server': serverName});

  Future<void> setUserId(String? userId) async {
    try {
      if (_usesDesktopAnalytics) {
        if (TelemetryConsent.isGranted) {
          DesktopAnalytics.instance.setUserId(userId);
        }
        return;
      }
      await _analyticsInstance?.setUserId(id: userId);
    } catch (e) {
      AppLog.error('Analytics error: $e');
    }
  }

  // The only events the core may report, and the fields each may carry.
  // Anything else the core sends is dropped. asn_number is the network's AS
  // number (DXcore 6.6.5); from_memory says the config that connected was
  // one the core remembered working on this network (6.6.6). health is what
  // the core's health monitor found: a connection that stopped carrying
  // traffic (dead), how long it had lasted and what recovered it, or one
  // that answers slowly (throttled).
  static const _coreEvents = <String, Set<String>>{
    'flowline': {'method', 'asn', 'asn_number', 'device'},
    'asn': {'method', 'asn', 'asn_number', 'device'},
    'flag': {'country', 'asn', 'asn_number', 'device'},
    'connect': {'method', 'step', 'asn', 'asn_number', 'device', 'from_memory'},
    'health': {
      'outcome',
      'step',
      'asn',
      'asn_number',
      'device',
      'connected_s',
      'recovered_by',
      'check_ms',
    },
  };

  /// The fields of a core event that may be sent, or null if the event may
  /// not be sent at all.
  @visibleForTesting
  static Map<String, String>? filterCoreEvent(
    String event,
    Map<String, String> parameters,
  ) {
    final allowed = _coreEvents[event];
    if (allowed == null) return null;
    return {
      for (final entry in parameters.entries)
        if (allowed.contains(entry.key)) entry.key: entry.value,
    };
  }

  Future<void> logCoreData(String event, Map<String, String> parameters) async {
    final filtered = filterCoreEvent(event, parameters);
    if (filtered == null) return;
    await _log(event, filtered);
  }

  Future<void> setUserProperty(String name, String? value) async {
    try {
      if (_usesDesktopAnalytics) {
        if (TelemetryConsent.isGranted) {
          DesktopAnalytics.instance.setUserProperty(name, value);
        }
        return;
      }
      await _analyticsInstance?.setUserProperty(name: name, value: value);
    } catch (e) {
      AppLog.error('Analytics error: $e');
    }
  }

  // Generic event logging for services
  Future<void> logEvent({
    required String name,
    Map<String, String>? parameters,
  }) => _log(name, parameters);
}
