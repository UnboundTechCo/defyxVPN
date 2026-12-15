import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/desktop_tunnel.dart';

/// The elevated tunnel on Windows and Linux: asking for its privileges,
/// starting it once the core is connected, and stopping it.
class DesktopTunnelCoordinator {
  DesktopTunnelCoordinator(this._vpn, {required this.onTunnelFailed});

  final VpnContext _vpn;

  /// Called with the reason when the tunnel's privileges are refused.
  final Future<void> Function(String? reason) onTunnelFailed;

  DesktopTunnel get _tunnel => DesktopTunnel.instance;

  String? get lastError => _tunnel.lastError;

  Future<bool> prepare() async {
    final granted = await _vpn.bridge.grantVpnPermission() ?? false;
    if (!granted) {
      return false;
    }
    if (!await _vpn.bridge.isVpnModeEnabled()) {
      return true;
    }

    final isReady = await _tunnel.prepare();
    if (!isReady) {
      _vpn.log.addLog(
        '[ERROR] Tunnel privileges refused: ${_tunnel.lastError}',
      );
      await onTunnelFailed(_tunnel.lastError);
    }
    return isReady;
  }

  Future<bool> start(SplitTunnelConfig splitTunnel) async {
    if (!await _vpn.bridge.isVpnModeEnabled()) {
      return true;
    }

    final isStarted = await _tunnel.start(
      mode: splitTunnel.mode.coreValue,
      rules: splitTunnel.rulesPayload,
      apps: splitTunnel.appsPayload,
      dns: await _vpn.bridge.getTunnelDns(),
    );
    if (!isStarted) {
      _vpn.log.addLog('[ERROR] Failed to start tunnel: ${_tunnel.lastError}');
    }
    return isStarted;
  }

  Future<void> stop() async {
    if (!_tunnel.isSupported) {
      return;
    }
    await _tunnel.stop();
  }
}
