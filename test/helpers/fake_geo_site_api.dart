import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/data/geo_site_api.dart';
import 'package:defyx_vpn/features/split_tunnel/data/geo_site_cache.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';

/// [GeoSiteApi] answering [lists], or throwing while [fails] is set.
/// [calls] counts the fetches.
class FakeGeoSiteApi implements GeoSiteApi {
  FakeGeoSiteApi([this.lists = const []]);

  List<GeoSiteList> lists;
  bool fails = false;
  int calls = 0;

  @override
  Future<List<GeoSiteList>> fetchAll() async {
    calls++;
    if (fails) throw StateError('offline');
    return lists;
  }
}

/// A repository over [api] and the mocked shared preferences, at [now].
GeoSiteRepository fakeGeoSiteRepository(
  FakeGeoSiteApi api, {
  DateTime Function()? now,
}) => GeoSiteRepository(() async => api, GeoSiteCache(), now: now);
