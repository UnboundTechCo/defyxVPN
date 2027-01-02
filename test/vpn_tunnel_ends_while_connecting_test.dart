// iPhone and Mac: the core runs in the tunnel. When the system ends that
// while the app connects, the app must say so instead of connecting for good.

import 'dart:async';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_updates_rig.dart';

const _failedOnce = [
  'vpn_connect_attempt',
  'vpn_connection_failed tunnel_failed trigger=attempt',
];

void main() {
  final rig = VpnUpdatesRig.install();

  void systemSays(String status) => rig.system.success({'status': status});

  Future<void> connecting() async {
    await rig.startConnecting();
    rig.startVpn!.complete();
    await rig.settle();
  }

  test('a tunnel that ended before the app showed that it connects', () async {
    rig.tunnelRuns = false;
    await rig.startConnecting();
    systemSays('disconnected');
    await rig.settle();
    expect(rig.status(), ConnectionStatus.loading);
    rig.startVpn!.complete();
    await rig.settle();

    expect(rig.status(), ConnectionStatus.error);
    expect(rig.analytics.events, _failedOnce);
  });

  test('a tunnel that ends while the core tries the methods', () async {
    await connecting();
    expect(rig.status(), ConnectionStatus.analyzing);

    systemSays('disconnected');
    await rig.settle();

    expect(rig.status(), ConnectionStatus.error);
    expect(rig.analytics.events, _failedOnce);
  });

  test('told twice, it fails once', () async {
    int failures() => Log()
        .getLogs()
        .split('\n')
        .where((line) => line.contains('Tunnel not created'))
        .length;
    await connecting();
    final before = failures();

    final stopping = rig.stopGate = Completer<void>();
    systemSays('disconnected');
    systemSays('disconnected');
    await rig.settle();
    stopping.complete();
    await rig.settle();

    expect(rig.status(), ConnectionStatus.error);
    expect(failures() - before, 1);
  });

  test('the next attempt connects as usual', () async {
    await connecting();
    systemSays('disconnected');
    await rig.settle();

    rig.startVpn = null;
    await connecting();
    rig.core.success('Data: VPN connected');
    await rig.settle();

    expect(rig.status(), ConnectionStatus.connected);
  });

  test('a tunnel that opens or runs changes nothing', () async {
    await connecting();
    for (final status in ['connecting', 'connected']) {
      systemSays(status);
      await rig.settle();
      expect(rig.status(), ConnectionStatus.analyzing);
    }
  });

  test('the end of a connection is no failure', () async {
    await connecting();
    rig.core.success('Data: VPN connected');
    await rig.settle();

    systemSays('disconnected');
    await rig.settle();

    expect(rig.status(), ConnectionStatus.disconnected);
  });
}
