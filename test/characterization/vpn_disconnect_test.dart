// Characterization: what the connection button and disconnectIfRunning do in
// each state, and the cleanup after a disconnect. Pins vpn.dart before the
// connection flow moves into its own class.
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/vpn_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() async {
    h.reset();
    h.container.read(groupStateProvider.notifier).setGroupName('gold');
    h.container.read(flowLineProvider.notifier)
      ..setStep(4)
      ..setTotalSteps(9);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vpn_enabled', true);
  });

  Future<void> expectCleared({required bool vpnDisabled}) async {
    expect(h.container.read(groupStateProvider).groupName, '');
    expect(h.container.read(flowLineProvider).step, 0);
    expect(h.container.read(flowLineProvider).totalSteps, 0);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('vpn_enabled'), vpnDisabled ? isFalse : isTrue);
  }

  test('button while connected: disconnect and clear', () async {
    h.setStatus(ConnectionStatus.connected);
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    expect(h.status, ConnectionStatus.disconnected);
    expect(h.methods, contains('disconnect'));
    expect(h.methods, isNot(contains('stopVPN')));
    await expectCleared(vpnDisabled: true);
  });

  test('button while analyzing: stopVPN and clear', () async {
    h.setStatus(ConnectionStatus.analyzing);
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    expect(h.status, ConnectionStatus.disconnected);
    expect(h.methods, contains('stopVPN'));
    expect(h.methods, isNot(contains('disconnect')));
    await expectCleared(vpnDisabled: false);
  });

  for (final status in [
    ConnectionStatus.loading,
    ConnectionStatus.disconnecting,
    ConnectionStatus.coreDown,
  ]) {
    test('button while ${status.name}: nothing happens', () async {
      h.setStatus(status);
      await h.run(() => h.vpn.handleConnectionButton(h.ref));
      expect(h.status, status);
      expect(h.methods, isEmpty);
    });
  }

  for (final status in [
    ConnectionStatus.disconnected,
    ConnectionStatus.error,
    ConnectionStatus.noInternet,
  ]) {
    test('button while ${status.name}: connects', () async {
      h.answers['connect'] = true;
      h.answers['grantVpnPermission'] = true;
      h.setStatus(status);
      await h.run(() => h.vpn.handleConnectionButton(h.ref));
      expect(h.status, ConnectionStatus.analyzing);
      expect(h.methods, contains('startVPN'));
    });
  }

  test('disconnectIfRunning: connected disconnects', () async {
    h.setStatus(ConnectionStatus.connected);
    await h.run(() => h.vpn.disconnectIfRunning(h.ref));
    expect(h.status, ConnectionStatus.disconnected);
    expect(h.methods, contains('disconnect'));
  });

  for (final status in [ConnectionStatus.analyzing, ConnectionStatus.loading]) {
    test('disconnectIfRunning: ${status.name} stops the VPN', () async {
      h.setStatus(status);
      await h.run(() => h.vpn.disconnectIfRunning(h.ref));
      expect(h.status, ConnectionStatus.disconnected);
      expect(h.methods, contains('stopVPN'));
    });
  }

  for (final status in [
    ConnectionStatus.disconnected,
    ConnectionStatus.error,
    ConnectionStatus.noInternet,
  ]) {
    test('disconnectIfRunning: ${status.name} does nothing', () async {
      h.setStatus(status);
      await h.run(() => h.vpn.disconnectIfRunning(h.ref));
      expect(h.status, status);
      expect(h.methods, isEmpty);
    });
  }

  test('refreshPing formats the native ping', () async {
    h.answers['calculatePing'] = 1234;
    await h.vpn.refreshPing();
    expect(h.methods, ['calculatePing']);
  });
}
