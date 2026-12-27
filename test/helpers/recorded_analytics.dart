import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';

/// Records the connection and feedback events, one line each, and the
/// methods they name; and the generic events with their parameters.
class RecordedAnalytics implements FirebaseAnalyticsService {
  final events = <String>[];
  final methods = <String>[];

  void _add(String event, String connectionMethod, [String? server]) {
    events.add(event);
    methods.add([connectionMethod, ?server].join(' via '));
  }

  void clear() {
    events.clear();
    methods.clear();
  }

  @override
  Future<void> logVpnConnectAttempt(String connectionMethod) async =>
      _add('vpn_connect_attempt', connectionMethod);

  @override
  Future<void> logVpnConnected(
    String connectionMethod,
    String? server,
    int durationSeconds, {
    required String trigger,
  }) async => _add('vpn_connected trigger=$trigger', connectionMethod, server);

  @override
  Future<void> logVpnConnectionFailed(
    String connectionMethod,
    String? server,
    int durationSeconds, {
    required String reason,
    required String trigger,
  }) async => _add(
    'vpn_connection_failed $reason trigger=$trigger',
    connectionMethod,
    server,
  );

  @override
  Future<void> logConfigFeedback(
    String connectionMethod, {
    required bool liked,
  }) async => _add('config_feedback liked=$liked', connectionMethod);

  @override
  Future<void> logEvent({
    required String name,
    Map<String, String>? parameters,
  }) async => events.add('$name ${parameters ?? const {}}');

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
