import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// iPhone and Mac: notices that the tunnel is gone while the app still
/// connects. The core runs in the tunnel's process and ends with it, so
/// nothing else would say so and the app would show "connecting" for good.
class AppleTunnelWatch {
  AppleTunnelWatch(this._vpn, {required this.onTunnelFailed});

  final VpnContext _vpn;
  final Future<void> Function(String? reason) onTunnelFailed;

  ProviderSubscription<int>? _ends;
  var _reporting = false;

  /// Call it before the tunnel opens; it then watches every later one too.
  void start() => _ends ??= _vpn.container.listen(
    tunnelEndsWhileConnectingProvider,
    (_, _) => _report(),
  );

  /// Call it once the app shows that it connects: the tunnel may have ended
  /// before. Does nothing where there is no such tunnel.
  Future<void> check() async {
    if (_ends == null || await _vpn.bridge.isTunnelRunning()) return;
    await _report();
  }

  /// Once, also when the system's word and [check] come at the same time.
  Future<void> _report() async {
    if (_reporting || _vpn.status != ConnectionStatus.analyzing) return;
    _reporting = true;
    try {
      await onTunnelFailed('the system ended it while connecting');
    } finally {
      _reporting = false;
    }
  }
}
