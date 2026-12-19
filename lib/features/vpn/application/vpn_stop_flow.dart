import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ending a connection from the UI: cancelling one that is still being
/// set up, or disconnecting one that is up.
class VpnStopFlow {
  VpnStopFlow(this._vpn, this._tunnels);

  final VpnContext _vpn;
  final VpnTunnelManager _tunnels;

  /// Cancels a connection being set up; [reason] ends its attempt.
  Future<void> stopVPN(WidgetRef ref, {required String reason}) async {
    _vpn.logAttemptFailed(reason);
    final connectionNotifier = ref.read(connectionStateProvider.notifier);
    connectionNotifier.setDisconnecting();
    await _tunnels.desktop.stop();
    await _vpn.bridge.stopVPN();
    _clearData(ref);
    connectionNotifier.setDisconnected();
  }

  /// Disconnects; [reason] ends a config switch still in progress, the
  /// only attempt that can be pending here.
  Future<void> disconnect(WidgetRef ref, {required String reason}) async {
    _vpn.logAttemptFailed(reason);
    final connectionNotifier = ref.read(connectionStateProvider.notifier);
    final vpnData = await _vpn.vpnData();
    connectionNotifier.setDisconnecting();
    await _tunnels.desktop.stop();
    await _vpn.bridge.disconnectVpn();
    _clearData(ref);
    await vpnData.disableVPN();
    connectionNotifier.setDisconnected();
    _vpn.analyticsService.logVpnDisconnected();
  }

  void _clearData(WidgetRef ref) {
    final groupNotifier = ref.read(groupStateProvider.notifier);
    groupNotifier.setGroupName("");
    _vpn.setConnectionTotalSteps(0);
    _vpn.setConnectionStep(0);
  }
}
