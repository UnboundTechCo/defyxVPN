// Characterization: a connect that follows another in the same run of the
// app, and whether it starts a tunnel or uses the one still up.
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/vpn_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() {
    h.reset();
    h.answers['grantVpnPermission'] = true;
    h.answers['connect'] = true;
    h.answers['startTunnel'] = true;
    h.answers['calculatePing'] = 42;
  });
  tearDown(() => VpnTunnelManager.platformOverride = null);

  Future<void> connect() async {
    h.calls.clear();
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    h.emit('Data: VPN connected');
    await h.settle();
    expect(h.status, ConnectionStatus.connected);
  }

  for (final os in ['ios', 'macos']) {
    test('on $os the tunnel starts anew after the system ended it', () async {
      VpnTunnelManager.platformOverride = os;
      await connect();
      expect(h.methods, contains('startTunnel'));

      // The core went with its process, so the app hears of the status only.
      h.setStatus(ConnectionStatus.disconnected);
      await connect();
      expect(h.methods, contains('startTunnel'));
    });
  }

  test('on android the tunnel the kill switch kept is used again', () async {
    VpnTunnelManager.platformOverride = 'android';
    final settings = h.container.read(settingsProvider.notifier);
    settings.toggleSetting('traffic_control', 'kill_switch');
    addTearDown(() => settings.toggleSetting('traffic_control', 'kill_switch'));
    h.emit('Data: VPN stopped'); // whatever the tests before left up
    await h.settle();
    await connect();
    expect(h.methods, contains('connect'));

    h.emit('Data: VPN stopped');
    await h.settle();
    expect(h.status, ConnectionStatus.error);
    await connect();
    expect(h.methods, isNot(contains('connect')));
  });
}
