import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:dio/dio.dart';

/// What the app asks of the market backend's country site lists.
abstract interface class GeoSiteApi {
  /// Every active country's list. All come at once, so the backend never
  /// learns which country the user picks.
  Future<List<GeoSiteList>> fetchAll();
}

/// [GeoSiteApi] over HTTP, through a client built with [options]. The
/// lists are public: the request carries no account.
class HttpGeoSiteApi implements GeoSiteApi {
  HttpGeoSiteApi(this._dio);

  static const _path = '/geo-site/all';
  static const _timeout = Duration(seconds: 20);

  /// The settings of the client the lists come through.
  static BaseOptions options(String baseUrl) => BaseOptions(
    baseUrl: baseUrl,
    headers: {'Accept': 'application/json'},
    connectTimeout: _timeout,
    receiveTimeout: _timeout,
  );

  final Dio _dio;

  @override
  Future<List<GeoSiteList>> fetchAll() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [
      for (final item in response.data ?? const [])
        if (item is Map<String, dynamic>) GeoSiteList.fromJson(item),
    ];
  }
}
