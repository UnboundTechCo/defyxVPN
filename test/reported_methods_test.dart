// Usage statistics and crash reports name an account method by its kind,
// never by its title, which holds the plan's or the seller's name.

import 'package:defyx_vpn/features/connection_methods/domain/reported_methods.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_fixtures.dart';
import 'helpers/vpn_updates_rig.dart';

void main() {
  final methods = ReportedMethods([
    methodItem('Gold DE', kind: 'premium'),
    methodItem('Gold SOS', kind: 'premium'),
    // From a flowline before `kind`.
    methodItem('Silver', isPremium: true),
    methodItem('NovaNet 30 GB', kind: 'market'),
    methodItem('NovaNet trial', kind: 'trial', isMarket: true),
    methodItem('Warp', kind: 'builtin'),
    methodItem('Psiphon'),
  ]);

  test('an account method goes by its kind, the others by their titles', () {
    expect(methods.named('Gold DE'), 'premium');
    expect(methods.named('Silver'), 'premium');
    expect(methods.named('NovaNet 30 GB'), 'market');
    expect(methods.named('NovaNet trial'), 'market');
    expect(methods.named('Psiphon'), 'Psiphon');
  });

  test('the app shows the method in use in capitals', () {
    expect(methods.named('GOLD DE'), 'premium');
    expect(methods.named('WARP'), 'WARP');
  });

  test('a method that is not in the settings is not named', () {
    expect(methods.named('Bronze'), 'unknown');
    expect(methods.named(''), '');
  });

  test('all methods in order, each name once', () {
    expect(methods.all, 'premium,market,Warp,Psiphon');
    expect(const ReportedMethods([]).all, 'auto');
  });

  group('the connect events', () {
    final rig = VpnUpdatesRig.install(
      flowline: [
        {'label': 'Gold DE', 'isPremium': true, 'enabled': true},
        {'label': 'NovaNet 30 GB', 'isMarket': true, 'enabled': true},
        {'label': 'Warp', 'enabled': true},
      ],
    );

    test('name no plan or seller', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core
        ..success('Data: Config label: Gold DE')
        ..success('Data: VPN connected');
      await rig.settle();

      expect(rig.analytics.methods, [
        'premium,market,Warp',
        'premium,market,Warp via premium',
      ]);
    });

    test('name no plan or seller when the connect fails', () async {
      await rig.startConnecting();
      rig.core
        ..success('Data: Config label: NovaNet 30 GB')
        ..success('Data: VPN failed');
      await rig.settle();

      expect(rig.analytics.methods, [
        'premium,market,Warp',
        'premium,market,Warp via market',
      ]);
    });

    test('name a method of the app as before', () async {
      await rig.startConnecting();
      rig.startVpn!.complete();
      rig.core
        ..success('Data: Config label: Warp')
        ..success('Data: VPN connected');
      await rig.settle();

      expect(rig.analytics.methods.last, 'premium,market,Warp via WARP');
    });
  });
}
