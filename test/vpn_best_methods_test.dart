// What the core says connects best: kept during a connection, and first in
// the lists the user never sorted once the connection has ended.
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;
  late SettingsNotifier settings;

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() {
    h.reset();
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
    settings = h.container.read(settingsProvider.notifier);
  });
  tearDown(() async {
    settings.noteBestMethods(const []);
    await settings.resetToDefault();
    expect(settings.getPattern(), 'A,B');
  });

  Future<void> emitBest(String titles) async {
    h.emit('Data: Best methods: $titles');
    await h.settle();
  }

  for (final ended in [
    ConnectionStatus.disconnected,
    ConnectionStatus.error,
    ConnectionStatus.noInternet,
  ]) {
    test('the list changes once the connection ended: ${ended.name}', () async {
      h.setStatus(ConnectionStatus.connected);
      await emitBest('B,A');
      expect(settings.getPattern(), 'A,B');
      // A move to another config connects anew.
      h.setStatus(ConnectionStatus.analyzing);
      expect(settings.getPattern(), 'A,B');

      h.setStatus(ended);
      expect(settings.getPattern(), 'B,A');
    });
  }

  test('a connect starts with the best, though the app missed the end of the '
      'last connection', () async {
    await emitBest('B');
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    expect((h.lastCall('startVPN').arguments as Map)['pattern'], 'B,A');
  });

  test('the user\'s own order stays', () async {
    final rows = [
      for (final title in ['A', 'B'])
        [
          settings.state.groups['connection_method']!.items
              .firstWhere((item) => item.title == title)
              .id,
        ],
    ];
    settings.reorderBlocks('connection_method', rows, 1, 0);
    h.setStatus(ConnectionStatus.connected);
    await emitBest('A,B');
    h.setStatus(ConnectionStatus.disconnected);
    expect(settings.getPattern(), 'B,A');

    // Reset puts the best first, also of what is known already.
    await emitBest('B');
    settings.reorderBlocks('connection_method', rows, 0, 1);
    await settings.resetToDefault();
    expect(settings.getPattern(), 'B,A');
  });
}
