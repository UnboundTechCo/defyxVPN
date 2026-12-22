// The app log says why the system tunnel was not created, as the native side
// reports it, instead of an unknown reason.

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_updates_rig.dart';

void main() {
  final rig = VpnUpdatesRig.install();

  Future<String> failTunnel() async {
    rig.tunnelFails = true;
    final from = Log().position;
    await rig.startConnecting();
    rig.startVpn!.complete();
    rig.core.success('Data: VPN connected');
    await rig.settle();
    expect(rig.status(), ConnectionStatus.error);
    return Log().linesSince(from).lines.join('\n');
  }

  test('the native reason is logged', () async {
    rig.tunnelError = 'no reply from the tunnel extension (VPN connecting)';

    expect(
      await failTunnel(),
      contains(
        '[ERROR] Tunnel not created: '
        'no reply from the tunnel extension (VPN connecting)',
      ),
    );
  });

  test('no native reason reads as unknown', () async {
    expect(
      await failTunnel(),
      contains('[ERROR] Tunnel not created: unknown reason'),
    );
  });
}
