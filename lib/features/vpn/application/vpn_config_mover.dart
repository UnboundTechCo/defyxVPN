import 'package:defyx_vpn/features/vpn/application/connect_attempt.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';

/// The user's moves while connected (ConfigMove). The core reports the
/// move like a connect: "connecting", then "connected" or "failed".
class VpnConfigMover {
  VpnConfigMover(this._vpn);

  final VpnContext _vpn;

  /// Asks the core for [move] while connected; false when it refused or
  /// nothing is connected.
  Future<bool> move(ConfigMove move) async {
    if (_vpn.status != ConnectionStatus.connected) return false;

    final hadTunnel = _vpn.isReconnectMode;
    _vpn.isReconnectMode = false;
    // Started before the call: the core can report where the move landed
    // before the call returns.
    _vpn.logAttemptFailed('superseded');
    _vpn.attempt.start(ConnectAttempt.forMove(move));
    final moving = await _vpn.bridge.move(move);
    if (moving) {
      _vpn.log.addLog('[INFO] Moving to the ${_name(move)}');
    } else {
      _vpn.attempt.end();
      _vpn.isReconnectMode = hadTunnel;
      _vpn.log.addLog('[INFO] ${_name(move)} refused: no config is connected');
    }
    return moving;
  }

  static String _name(ConfigMove move) => switch (move) {
    ConfigMove.nextConfig => 'next config',
    ConfigMove.previousConfig => 'previous config',
    ConfigMove.nextGroup => 'next group',
    ConfigMove.previousGroup => 'previous group',
  };
}
