import 'dart:convert';
import 'dart:io';

/// Posts one GA4 Measurement Protocol request for DesktopAnalytics.
abstract final class MeasurementTransport {
  static const _requestTimeout = Duration(seconds: 15);

  static final _endpoint = Uri.https('www.google-analytics.com', '/mp/collect');

  // Goes through AppTraffic, so while the VPN is up this leaves through it.
  static Future<void> post({
    required String measurementId,
    required String apiSecret,
    required Map<String, Object?> body,
  }) async {
    final client = HttpClient()..connectionTimeout = _requestTimeout;
    try {
      final uri = _endpoint.replace(
        queryParameters: {
          'measurement_id': measurementId,
          'api_secret': apiSecret,
        },
      );
      final request = await client.postUrl(uri).timeout(_requestTimeout);
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
      final response = await request.close().timeout(_requestTimeout);
      await response.drain<void>();
    } finally {
      client.close(force: true);
    }
  }
}
