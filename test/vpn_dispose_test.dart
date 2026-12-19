// VPN.dispose stops the event handling it starts. In its own file, because
// the VPN is one instance per isolate and dispose ends it for good.
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dispose stops handling progress events', () async {
    final h = await VpnHarness.start();

    h.emit('Data: before dispose');
    await h.settle();
    expect(Log().getLogs(), contains('Data: before dispose'));

    h.vpn.dispose();
    await h.settle();
    h.emit('Data: after dispose');
    await h.settle();
    expect(Log().getLogs(), isNot(contains('Data: after dispose')));
  });
}
