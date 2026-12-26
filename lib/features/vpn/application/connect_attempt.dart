import 'package:defyx_vpn/features/vpn/domain/config_move.dart';

/// The connection attempt in progress, so that analytics can end each one
/// with exactly one outcome event: `vpn_connected` or `vpn_connection_failed`.
///
/// [trigger] says what started the attempt and is sent with its outcome:
/// `attempt` for a connect logged with `vpn_connect_attempt`, or the move
/// the user made while connected ([forMove]). An outcome with no attempt
/// pending, such as of a move made in Android's notification, is sent as
/// `reconnect`. Before the config moves, `next_config` was what
/// `next_group` is now.
class ConnectAttempt {
  ConnectAttempt({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const attempt = 'attempt';
  static const nextConfig = 'next_config';
  static const previousConfig = 'previous_config';
  static const nextGroup = 'next_group';
  static const previousGroup = 'previous_group';
  static const reconnect = 'reconnect';

  /// The trigger of an attempt that [move] started.
  static String forMove(ConfigMove move) => switch (move) {
    ConfigMove.nextConfig => nextConfig,
    ConfigMove.previousConfig => previousConfig,
    ConfigMove.nextGroup => nextGroup,
    ConfigMove.previousGroup => previousGroup,
  };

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
