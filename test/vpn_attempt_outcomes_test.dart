// Analytics: every connect attempt ends in exactly one outcome event.

import 'dart:async';

import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/container_widget_ref.dart';
import 'helpers/vpn_updates_rig.dart';

void main() {
  final rig = VpnUpdatesRig.install();

  group('every attempt ends in one outcome event', () {
    Future<void> connect() async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core.success('Data: VPN connected');
      await rig.settle();
      expect(rig.status(), ConnectionStatus.connected);
    }

    test('connected, logged before the ping answers', () async {
      rig.pingGate = Completer<void>();
      await connect();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connected trigger=attempt',
      ]);
    });

    test('the core failing', () async {
      await rig.startConnecting();
      rig.core.success('Data: VPN failed');
      await rig.settle();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed core_failed trigger=attempt',
      ]);
    });

    test('the user stopping it, logged once', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      await rig.settle();
      expect(rig.status(), ConnectionStatus.analyzing);

      await rig.vpn.handleConnectionButton(ContainerWidgetRef(rig.container));
      rig.core
        ..success('Data: VPN cancelled')
        ..success('Data: VPN stopped');
      await rig.settle();

      expect(rig.status(), ConnectionStatus.disconnected);
      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed user_stopped trigger=attempt',
      ]);
    });

    test('the app stopping it', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      await rig.settle();

      await rig.vpn.disconnectIfRunning(ContainerWidgetRef(rig.container));
      await rig.settle();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed app_stopped trigger=attempt',
      ]);
    });

    test('the core stopping', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core.success('Data: VPN stopped');
      await rig.settle();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed stopped trigger=attempt',
      ]);
    });

    test('the core cancelling', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core.success('Data: VPN cancelled');
      await rig.settle();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed cancelled trigger=attempt',
      ]);
    });

    test('the service being destroyed', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core.success('VPN Service Destroyed');
      await rig.settle();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed service_destroyed trigger=attempt',
      ]);
    });

    test('the core failing to start', () async {
      rig.startVpnThrows = true;
      await rig.startConnecting();

      expect(rig.status(), ConnectionStatus.error);
      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed start_error trigger=attempt',
      ]);
    });

    test('the tunnel not being created', () async {
      rig.tunnelFails = true;
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core.success('Data: VPN connected');
      await rig.settle();

      expect(rig.status(), ConnectionStatus.error);
      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed tunnel_failed trigger=attempt',
      ]);
    });

    test('a reconnect and a later failure belong to no attempt', () async {
      await connect();
      rig.core
        ..success('Data: VPN connecting')
        ..success('Data: VPN connected')
        ..success('Data: VPN failed');
      await rig.settle();

      expect(rig.analytics.events, [
        'vpn_connect_attempt',
        'vpn_connected trigger=attempt',
        'vpn_connected trigger=reconnect',
        'vpn_connection_failed core_failed trigger=reconnect',
      ]);
    });

    for (final (move, trigger) in [
      (ConfigMove.nextConfig, 'next_config'),
      (ConfigMove.previousConfig, 'previous_config'),
      (ConfigMove.nextGroup, 'next_group'),
      (ConfigMove.previousGroup, 'previous_group'),
    ]) {
      test('a switch by ${move.name}', () async {
        await connect();
        expect(await rig.vpn.move(move), isTrue);
        rig.core
          ..success('Data: VPN connecting')
          ..success('Data: VPN connected');
        await rig.settle();

        expect(rig.analytics.events, [
          'vpn_connect_attempt',
          'vpn_connected trigger=attempt',
          'vpn_connected trigger=$trigger',
        ]);
      });
    }
  });
}
