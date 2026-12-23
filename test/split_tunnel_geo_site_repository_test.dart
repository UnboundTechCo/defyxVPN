import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_geo_site_api.dart';
import 'helpers/fake_secure_storage.dart';

const _iran = GeoSiteList(
  countryCode: 'ir',
  name: 'Iran',
  addresses: ['bmi.ir'],
);
const _russia = GeoSiteList(countryCode: 'ru', name: 'Russia');

void main() {
  late FakeGeoSiteApi api;
  late DateTime now;
  late GeoSiteRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeGeoSiteApi([_iran]);
    now = DateTime.utc(2026, 12, 23, 8);
    repository = fakeGeoSiteRepository(api, now: () => now);
  });

  group('GeoSiteRepository', () {
    test('keeps what it fetched', () async {
      expect(await repository.cached(), isEmpty);

      await repository.refresh();

      expect((await repository.cached()).single.toJson(), _iran.toJson());
    });

    test('a failed fetch keeps the old lists', () async {
      await repository.refresh();
      api.fails = true;

      await expectLater(repository.refresh(), throwsStateError);
      expect(await repository.cached(), hasLength(1));
    });

    test('refreshes only lists older than the max age', () async {
      await repository.refreshIfStale();
      now = now.add(const Duration(hours: 1));
      await repository.refreshIfStale();
      expect(api.calls, 1);

      now = now.add(GeoSiteRepository.maxAge);
      await repository.refreshIfStale();
      expect(api.calls, 2);
    });

    test('a refresh when stale never throws', () async {
      api.fails = true;
      await expectLater(repository.refreshIfStale(), completes);
    });
  });

  group('geoSiteListsProvider', () {
    ProviderContainer container() {
      final container = ProviderContainer(
        overrides: [geoSiteRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      return container;
    }

    Future<List<AsyncValue<List<GeoSiteList>>>> states() async {
      final seen = <AsyncValue<List<GeoSiteList>>>[];
      container().listen(
        geoSiteListsProvider,
        (_, next) => seen.add(next),
        fireImmediately: true,
      );
      await pumpEventQueue();
      return seen;
    }

    test('shows the kept lists, then the fresh ones', () async {
      await repository.refresh();
      api.lists = [_iran, _russia];

      final values = [for (final s in await states()) s.valueOrNull?.length];

      expect(values, [null, 1, 2]);
    });

    test('keeps showing the kept lists when the fetch fails', () async {
      await repository.refresh();
      api.fails = true;

      final last = (await states()).last;

      expect(last.hasError, isFalse);
      expect(last.value, hasLength(1));
    });

    test('fails when nothing is kept and the fetch fails', () async {
      api.fails = true;

      expect((await states()).last.hasError, isTrue);
    });
  });

  group('SplitTunnelNotifier', () {
    late ProviderContainer container;
    late SplitTunnelNotifier notifier;

    setUp(() async {
      container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(FakeSecureStorage()),
          geoSiteRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      notifier = container.read(splitTunnelProvider.notifier);
      await repository.refresh();
      await notifier.addRule(SplitTunnelRuleType.domain, 'example.com');
      await notifier.setMode(SplitTunnelMode.excludeSelected);
    });

    test('gives the tunnel the picked country with the own rules', () async {
      await notifier.setGeoSite('ir');

      final config = await notifier.tunnelConfig();

      expect(config.rules.map((r) => r.label), [
        'domain:example.com',
        'domain:bmi.ir',
      ]);
      expect(container.read(splitTunnelProvider).rules, hasLength(1));
    });

    test('picking none gives the tunnel the own rules only', () async {
      await notifier.setGeoSite('ir');
      await notifier.setGeoSite(null);

      expect((await notifier.tunnelConfig()).rules, hasLength(1));
    });

    test('refreshes the lists after connecting only with a pick', () async {
      now = now.add(GeoSiteRepository.maxAge);
      await notifier.refreshGeoSites();
      expect(api.calls, 1);

      await notifier.setGeoSite('ir');
      await notifier.refreshGeoSites();
      expect(api.calls, 2);
    });
  });
}
