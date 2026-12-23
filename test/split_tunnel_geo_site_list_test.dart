import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:flutter_test/flutter_test.dart';

const _iran = GeoSiteList(
  countryCode: 'ir',
  name: 'Iran',
  nativeName: 'ایران',
  addresses: ['bmi.ir', '185.143.232.0/22', 'not a site', '2.2.2.2'],
);

const _russia = GeoSiteList(
  countryCode: 'ru',
  name: 'Russia',
  addresses: ['gosuslugi.ru'],
);

SplitTunnelRule _domain(String value) =>
    SplitTunnelRule(type: SplitTunnelRuleType.domain, value: value);

SplitTunnelRule _geoip(String value) =>
    SplitTunnelRule(type: SplitTunnelRuleType.geoip, value: value);

void main() {
  group('GeoSiteList', () {
    test('reads the backend list', () {
      final list = GeoSiteList.fromJson({
        'country_code': 'IR',
        'name': 'Iran',
        'native_name': 'ایران',
        'addresses': ['bmi.ir', 7, null],
        'updated_at': '2026-12-02T00:00:00.000Z',
      });

      expect(list.countryCode, 'ir');
      expect(list.displayName, 'ایران');
      expect(list.addresses, ['bmi.ir']);
      expect(GeoSiteList.fromJson(list.toJson()).toJson(), list.toJson());
    });

    test('turns domains into domain rules, IP ranges into geoip rules', () {
      expect(_iran.rules, [
        _domain('bmi.ir'),
        _geoip('185.143.232.0/22'),
        _geoip('2.2.2.2'),
      ]);
    });

    test('draws the flag from the code', () {
      expect(_iran.flag, '🇮🇷');
      expect(const GeoSiteList(countryCode: '', name: 'x').flag, '');
    });

    test('shows the English name when there is no own one', () {
      expect(_russia.displayName, 'Russia');
    });

    test('is found by its code or either name', () {
      for (final query in ['', 'ir', 'IRA', 'ایر']) {
        expect(_iran.matches(query), isTrue, reason: query);
      }
      expect(_iran.matches('rus'), isFalse);
    });
  });

  group('withGeoSites', () {
    final own = _domain('example.com');
    final config = SplitTunnelConfig(
      mode: SplitTunnelMode.excludeSelected,
      rules: [own, _domain('bmi.ir')],
      geoSite: 'ir',
    );

    test('adds the picked country after the own rules, once each', () {
      expect(withGeoSites(config, [_russia, _iran]).rules, [
        own,
        _domain('bmi.ir'),
        _geoip('185.143.232.0/22'),
        _geoip('2.2.2.2'),
      ]);
    });

    test('adds nothing outside the exclude mode', () {
      for (final mode in [SplitTunnelMode.off, SplitTunnelMode.onlySelected]) {
        final other = config.copyWith(mode: mode);
        expect(withGeoSites(other, [_iran]).rules, other.rules);
      }
    });

    test('adds nothing when no country is picked or it is gone', () {
      expect(withGeoSites(config.withGeoSite(null), [_iran]).rules, [
        own,
        _domain('bmi.ir'),
      ]);
      expect(withGeoSites(config, [_russia]).rules, config.rules);
    });
  });

  group('SplitTunnelConfig.geoSite', () {
    test('is saved and loaded with the rest', () {
      final config = const SplitTunnelConfig(
        mode: SplitTunnelMode.excludeSelected,
      ).withGeoSite('ir');

      final loaded = SplitTunnelConfig.fromJson(config.toJson());

      expect(loaded.geoSite, 'ir');
      expect(loaded.copyWith(apps: ['x']).geoSite, 'ir');
    });

    test('is none in settings saved before it existed', () {
      final loaded = SplitTunnelConfig.fromJson({
        'mode': 'excludeSelected',
        'rules': ['domain:example.com'],
        'apps': [],
      });

      expect(loaded.geoSite, isNull);
      expect(loaded.toJson().containsKey('geoSite'), isFalse);
    });
  });
}
