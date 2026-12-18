import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// Turns connection state changes into [InsightsHistory] updates: an
/// attempt from loading until connected or failed, and protected time from
/// connected until the VPN leaves it. Cancelled attempts and lost internet
/// don't count against a method.
class ConnectionTracker {
  DateTime? _attemptStart;
  DateTime? _connectedSince;
  String _method = '';

  /// The connection method's group, as the core reports it.
  void noteMethod(String method) {
    if (method.isNotEmpty) _method = method.toUpperCase();
  }

  /// The change [state] makes to the history, or null for none.
  InsightsHistory Function(InsightsHistory)? onState(
    ConnectionState state,
    DateTime now,
  ) {
    final status = state.status;
    final since = _connectedSince;
    if (status == ConnectionStatus.connected) {
      if (since != null) return null;
      _connectedSince = state.connectedAt ?? now;
      final start = _attemptStart;
      _attemptStart = null;
      if (start == null) return null;
      final method = _method;
      return (h) => h.addAttempt(
        now,
        connected: true,
        method: method,
        took: now.difference(start),
      );
    }
    _connectedSince = null;
    final ended = since == null
        ? null
        : (InsightsHistory h) => h.addProtected(since, now);
    final failed = _attemptEnd(status, now);
    if (ended == null) return failed;
    if (failed == null) return ended;
    return (h) => failed(ended(h));
  }

  InsightsHistory Function(InsightsHistory)? _attemptEnd(
    ConnectionStatus status,
    DateTime now,
  ) {
    switch (status) {
      case ConnectionStatus.loading || ConnectionStatus.analyzing:
        _attemptStart ??= now;
        return null;
      case ConnectionStatus.error || ConnectionStatus.coreDown:
        if (_attemptStart == null) return null;
        _attemptStart = null;
        final method = _method;
        return (h) => h.addAttempt(now, connected: false, method: method);
      default:
        _attemptStart = null;
        return null;
    }
  }
}
