import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/data/geo_site_api.dart';
import 'package:defyx_vpn/features/split_tunnel/data/geo_site_cache.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The country lists: the kept ones at once, fresh ones when the backend
/// answers.
class GeoSiteRepository {
  GeoSiteRepository(this._api, this._cache, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// How old kept lists may get before a connection refreshes them.
  static const maxAge = Duration(hours: 12);

  final Future<GeoSiteApi> Function() _api;
  final GeoSiteCache _cache;
  final DateTime Function() _now;

  Future<List<GeoSiteList>> cached() async =>
      (await _cache.read())?.lists ?? const [];

  /// Fetches the lists and keeps them. Throws when the backend does not
  /// answer, and the kept lists stay.
  Future<List<GeoSiteList>> refresh() async {
    final lists = await (await _api()).fetchAll();
    await _cache.write(lists, _now());
    return lists;
  }

  /// Refreshes when nothing is kept or it is older than [maxAge]. Never
  /// throws: a failure waits for the next try.
  Future<void> refreshIfStale() async {
    final snapshot = await _cache.read();
    if (snapshot != null && _now().difference(snapshot.fetchedAt) < maxAge) {
      return;
    }
    try {
      await refresh();
    } catch (e) {
      AppLog.warning('Geo sites not refreshed: $e');
    }
  }
}

final geoSiteRepositoryProvider = Provider<GeoSiteRepository>((ref) {
  Future<GeoSiteApi> api() async {
    final baseUrl = await premiumBaseUrl(ref.read(flowlineServiceProvider));
    if (baseUrl.isEmpty) throw StateError('No backend address');
    return HttpGeoSiteApi(Dio(HttpGeoSiteApi.options(baseUrl)));
  }

  return GeoSiteRepository(api, GeoSiteCache());
});

/// The lists the Country tab shows: the kept ones first, then the fresh
/// ones. It fails only when none are kept and the backend does not answer.
final geoSiteListsProvider = StreamProvider.autoDispose<List<GeoSiteList>>((
  ref,
) async* {
  final repository = ref.watch(geoSiteRepositoryProvider);
  final kept = await repository.cached();
  if (kept.isNotEmpty) yield kept;
  try {
    yield await repository.refresh();
  } catch (e) {
    if (kept.isEmpty) rethrow;
    AppLog.warning('Geo sites not refreshed, showing the kept ones: $e');
  }
});
