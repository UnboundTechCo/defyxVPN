// How the VPN handles the core's progress messages: in order, one at a
// time, without waiting for a frame, and past one that fails.

import 'dart:async';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_updates_rig.dart';

void main() {
  final rig = VpnUpdatesRig.install();

  test('connects when the core connects before startVPN returns', () async {
    await rig.startConnecting();
    expect(rig.status(), ConnectionStatus.loading);

    rig.core.success('Data: VPN connected');
    await rig.settle();
    expect(rig.status(), ConnectionStatus.connected);

    rig.startVpn!.complete();
    await rig.settle();
    expect(rig.status(), ConnectionStatus.connected);
  });

  test('connects with no frame drawn while connecting', () async {
    await rig.startConnecting();
    rig.startVpn!.complete();
    await rig.settle();
    expect(rig.status(), ConnectionStatus.analyzing);

    rig.core
      ..success('Data: Config Numbers: 3')
      ..success('Data: Config index: 1')
      ..success('Data: Config label: Built-in')
      ..success('Data: VPN connected');
    await rig.settle();

    expect(rig.status(), ConnectionStatus.connected);
    expect(rig.container.read(flowLineProvider).totalSteps, 3);
  });

  test('a failure before startVPN returns is not covered up', () async {
    await rig.startConnecting();

    rig.core.success('Data: VPN failed');
    await rig.settle();
    expect(rig.status(), ConnectionStatus.error);

    rig.startVpn!.complete();
    await rig.settle();
    expect(rig.status(), ConnectionStatus.error);
  });

  test('a stop during tunnel creation waits for it and disconnects', () async {
    await rig.startConnecting();
    rig.startVpn!.complete();
    await rig.settle();
    rig.tunnelGate = Completer<void>();

    rig.core
      ..success('Data: VPN connected')
      ..success('Data: VPN stopped');
    await rig.settle();
    expect(rig.status(), ConnectionStatus.analyzing);

    rig.tunnelGate!.complete();
    await rig.settle();
    expect(rig.status(), ConnectionStatus.disconnected);
  });

  test('logs every line on arrival and goes on after a bad one', () async {
    final from = Log().position;

    rig.core
      ..success('12:00:00: first')
      ..success('Data: Config index: x')
      ..success('Data: Firebase {"title":"event"}')
      ..success('Data: Config Numbers: 4')
      ..success('12:00:01: last');
    await rig.settle();

    final lines = Log().linesSince(from).lines;
    expect(lines.where((line) => !line.startsWith('[ERROR]')), [
      '12:00:00: first',
      'Data: Config index: x',
      'Data: Config Numbers: 4',
      '12:00:01: last',
    ]);
    expect(
      lines,
      contains(
        '[ERROR] Core message not handled: '
        'FormatException: Invalid radix-10 number (at character 1)',
      ),
    );
    expect(rig.container.read(flowLineProvider).totalSteps, 4);
  });
}
