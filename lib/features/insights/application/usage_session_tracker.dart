import 'package:defyx_vpn/features/insights/domain/usage_session.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// Turns connection state changes into finished [UsageSession]s: a session
/// starts when the VPN connects and ends when it leaves `connected`.
class UsageSessionTracker {
  DateTime? _start;
  String _protocol = '';
  String _location = '';

  bool get isTracking => _start != null;

  /// The connection method's group, as the core reports it.
  void noteProtocol(String protocol) {
    if (protocol.isNotEmpty) _protocol = protocol.toUpperCase();
  }

  /// The exit country's code, once it is known.
  void noteLocation(String? location) {
    if (location != null && location.isNotEmpty) {
      _location = location.toLowerCase();
    }
  }

  /// The session that [state] ends, or null.
  UsageSession? onState(ConnectionState state, DateTime now) {
    final start = _start;
    if (state.status == ConnectionStatus.connected) {
      if (start == null) {
        _start = state.connectedAt ?? now;
        _location = '';
      }
      return null;
    }
    if (start == null) return null;
    _start = null;
    final duration = now.difference(start);
    if (duration <= Duration.zero) return null;
    return UsageSession(
      start: start,
      duration: duration,
      protocol: _protocol,
      location: _location,
    );
  }
}
