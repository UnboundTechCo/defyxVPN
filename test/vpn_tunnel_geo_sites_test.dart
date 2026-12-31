import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_geo_site_api.dart';
import 'helpers/fake_secure_storage.dart';

/// Keeps the rules each platform call is given.
class _RulesBridge implements VpnBridge {
  final rules = <String, List<dynamic>>{};

  @override
  Future<bool?> connectVpn({String? mode, String? rules, String? apps}) async {
    this.rules['android'] = jsonDecode(rules!) as List<dynamic>;
    return true;
  }

  @override
  Future<bool> startTunnel({
    required String mode,
    required String rules,
    required String apps,
    String dns = '',
  }) async {
    this.rules['ios'] = jsonDecode(rules) as List<dynamic>;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _RulesBridge bridge;
  late VpnContext vpn;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final repository = fakeGeoSiteRepository(
      FakeGeoSiteApi([
        const GeoSiteList(
          countryCode: 'ir',
          name: 'Iran',
          addresses: ['bmi.ir', '185.143.232.0/22'],
        ),
      ]),
    );
    await repository.refresh();
    bridge = _RulesBridge();
    vpn = VpnContext(bridge: bridge)
      ..container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(FakeSecureStorage()),
          geoSiteRepositoryProvider.overrideWithValue(repository),
        ],
      );
    addTearDown(vpn.container.dispose);
    addTearDown(() => VpnTunnelManager.platformOverride = null);
  });

  Future<List<dynamic>> rulesOn(String os) async {
    VpnTunnelManager.platformOverride = os;
    await VpnTunnelManager(vpn).createTunnel();
    return bridge.rules[os == 'macos' ? 'ios' : os]!;
  }

  /// The user picks Iran, which turns on the exclude mode, then sets [mode].
  Future<void> pickThenUse(SplitTunnelMode mode) async {
    final notifier = vpn.read(splitTunnelProvider.notifier);
    await notifier.addRule(SplitTunnelRuleType.domain, 'example.com');
    await notifier.setGeoSite('ir');
    await notifier.setMode(mode);
  }

  for (final os in ['android', 'ios', 'macos']) {
    test('the picked country skips the tunnel on $os', () async {
      await pickThenUse(SplitTunnelMode.excludeSelected);

      expect(await rulesOn(os), [
        'domain:example.com',
        'domain:bmi.ir',
        'geoip:185.143.232.0/22',
      ]);
    });
  }

  test('each connection says in the log what skips the tunnel', () async {
    await pickThenUse(SplitTunnelMode.excludeSelected);
    final start = vpn.log.position;

    await rulesOn('android');

    expect(vpn.log.linesSince(start).lines, [
      '[INFO] Split tunnel: skipping the VPN: 1 website',
      '[INFO] Split tunnel: skipping the VPN: 2 sites of IR',
    ]);
  });

  test(
    'moved to another mode after picking, the country is not sent',
    () async {
      await pickThenUse(SplitTunnelMode.onlySelected);

      expect(await rulesOn('android'), ['domain:example.com']);
    },
  );
}
