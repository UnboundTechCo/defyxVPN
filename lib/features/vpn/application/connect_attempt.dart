/// The connection attempt in progress, so that analytics can end each one
/// with exactly one outcome event: `vpn_connected` or `vpn_connection_failed`.
///
/// [trigger] says what started the attempt and is sent with its outcome:
/// `attempt` for a connect logged with `vpn_connect_attempt`, `next_config`
/// for a switch to the next config. An outcome with no attempt pending, such
/// as the core reconnecting on its own, is sent as `reconnect`.
class ConnectAttempt {
  ConnectAttempt({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const attempt = 'attempt';
  static const nextConfig = 'next_config';
  static const reconnect = 'reconnect';

  final DateTime Function() _now;
  DateTime? _startedAt;
  String _trigger = attempt;

  bool get isPending => _startedAt != null;

  void start(String trigger) {
    _startedAt = _now();
    _trigger = trigger;
  }

  /// Ends the pending attempt and returns what started it and how long it
  /// took. Null when none is pending, so an attempt is ended only once.
  ({String trigger, int seconds})? end() {
    final startedAt = _startedAt;
    if (startedAt == null) return null;
    _startedAt = null;
    return (trigger: _trigger, seconds: _now().difference(startedAt).inSeconds);
  }
}
