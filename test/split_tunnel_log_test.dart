// What the app's log says about split tunneling on each connection.
import 'package:defyx_vpn/core/logging/log_redactor.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_log.dart';
import 'package:flutter_test/flutter_test.dart';

const _rules = [
  SplitTunnelRule(type: SplitTunnelRuleType.domain, value: 'mybank.com'),
  SplitTunnelRule(type: SplitTunnelRuleType.geoip, value: '185.1.0.0/16'),
  SplitTunnelRule(type: SplitTunnelRuleType.geoip, value: '2a00::/12'),
  SplitTunnelRule(type: SplitTunnelRuleType.geoip, value: 'ir'),
];
const _iran = GeoSiteList(
  countryCode: 'ir',
  name: 'Iran',
  addresses: ['bmi.ir', '185.143.232.0/22'],
);

List<String> _lines(
  SplitTunnelConfig config, [
  List<GeoSiteList> lists = const [],
]) => splitTunnelLogLines(config, withGeoSites(config, lists));

void main() {
  test('says when it is off, whatever is still picked', () {
    expect(_lines(const SplitTunnelConfig(rules: _rules, apps: ['a'])), [
      '[INFO] Split tunnel: off',
    ]);
  });

  test('counts what skips the VPN, and names no app or site', () {
    final lines = _lines(
      const SplitTunnelConfig(
        mode: SplitTunnelMode.excludeSelected,
        rules: _rules,
        apps: ['com.my.bank', 'com.my.chat'],
      ),
    );
    expect(lines, [
      '[INFO] Split tunnel: skipping the VPN: '
          '2 apps, 1 website, 2 addresses, countries IR by address',
    ]);
    expect(redactLog(lines.single), lines.single);
  });

  test('counts what alone uses the VPN, also when nothing is picked', () {
    const mode = SplitTunnelMode.onlySelected;
    expect(_lines(const SplitTunnelConfig(mode: mode, apps: ['com.my.chat'])), [
      '[INFO] Split tunnel: using the VPN, only: 1 app',
    ]);
    expect(_lines(const SplitTunnelConfig(mode: mode)), [
      '[INFO] Split tunnel: using the VPN, only: nothing picked',
    ]);
  });

  group('the picked country', () {
    const config = SplitTunnelConfig(
      mode: SplitTunnelMode.excludeSelected,
      apps: ['com.my.bank'],
      geoSite: 'ir',
    );

    test('has its sites counted', () {
      expect(_lines(config, [_iran]), [
        '[INFO] Split tunnel: skipping the VPN: 1 app',
        '[INFO] Split tunnel: skipping the VPN: 2 sites of IR',
      ]);
    });

    test('is a warning while its list is missing', () {
      expect(_lines(config).last, startsWith('[WARNING] Split tunnel: no'));
    });

    test('is not mentioned where the mode leaves it out', () {
      expect(
        _lines(config.copyWith(mode: SplitTunnelMode.onlySelected), [_iran]),
        hasLength(1),
      );
    });
  });
}
