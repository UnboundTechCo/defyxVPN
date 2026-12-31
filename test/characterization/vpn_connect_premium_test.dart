// A premium sign-in's token lasts minutes, and a blocked network keeps the app
// from getting a new one until the VPN is up.
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/vpn_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('once connected, the flowline is asked for with a new token', () async {
    final h = await VpnHarness.start();
    h.answers['startTunnel'] = true;
    h.answers['connect'] = true;
    h.answers['calculatePing'] = 42;
    Future<void> connect() async {
      h.flowline.saves.clear();
      h.setStatus(ConnectionStatus.analyzing);
      h.emit('Data: VPN connected');
      await h.settle();
      expect(h.status, ConnectionStatus.connected);
    }

    h.storage.values.addAll({
      premiumTokenKey: 'ran out',
      premiumRefreshTokenKey: 'refresh',
      premiumTokenExpiresAtKey: DateTime(2026).toIso8601String(),
    });
    final tokens = h.container.read(sessionTokensProvider);
    expect(await tokens.accessToken(), 'ran out', reason: 'no server here');

    // However fresh the last flowline is: it was asked for with that token.
    await connect();
    expect(h.flowline.saves, [(offlineMode: false, forceUpdate: true)]);

    await connect();
    expect(h.flowline.saves, [(offlineMode: false, forceUpdate: false)]);
  });
}
