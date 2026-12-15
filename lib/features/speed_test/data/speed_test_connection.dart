import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// The Dio a speed test run uses: through the VPN core's local proxy when
/// [routeThroughVpnProxy] is set and the proxy accepts connections,
/// otherwise directly. [useProxy] says which.
Future<({Dio dio, bool useProxy})> openSpeedTestDio({
  required bool routeThroughVpnProxy,
  required String baseUrl,
  required String proxyHost,
  required int proxyPort,
}) async {
  final useProxy =
      routeThroughVpnProxy && await _isReachable(proxyHost, proxyPort);
  if (routeThroughVpnProxy && !useProxy) {
    AppLog.debug(
      'Speed test: VPN proxy $proxyHost:$proxyPort is not reachable, '
      'measuring the direct connection instead',
    );
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: SpeedMeasurementConfig.connectTimeout,
      receiveTimeout: SpeedMeasurementConfig.receiveTimeout,
      sendTimeout: SpeedMeasurementConfig.sendTimeout,
      headers: {'User-Agent': SpeedMeasurementConfig.userAgent},
      // Error responses (e.g. 429 rate limiting) must never count as data.
      validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
    ),
  );
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient()..idleTimeout = const Duration(seconds: 15);
      // Explicit both ways: the app-wide AppTraffic proxy must not
      // decide which connection the test measures.
      client.findProxy = useProxy
          ? (_) => 'PROXY $proxyHost:$proxyPort'
          : (_) => 'DIRECT';
      return client;
    },
  );

  AppLog.debug(
    'Speed test: ${useProxy ? 'through the VPN proxy' : 'direct connection'}',
  );
  return (dio: dio, useProxy: useProxy);
}

Future<bool> _isReachable(String host, int port) async {
  try {
    final socket = await Socket.connect(
      host,
      port,
      timeout: SpeedMeasurementConfig.vpnProxyProbeTimeout,
    );
    socket.destroy();
    return true;
  } catch (_) {
    return false;
  }
}
