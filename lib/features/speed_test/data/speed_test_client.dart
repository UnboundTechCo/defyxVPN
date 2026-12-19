import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:defyx_vpn/features/speed_test/data/server_time_parser.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_connection.dart';
import 'package:defyx_vpn/features/speed_test/data/upload_payload.dart';
import 'package:defyx_vpn/features/speed_test/data/rate_limit_retry_delay.dart';
import 'package:defyx_vpn/features/speed_test/data/transfer_sample.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_exceptions.dart';

/// HTTP client for one speed test run against speed.cloudflare.com.
///
/// Each run gets its own client so the test never changes the app-wide one,
/// and so cancelling the run aborts its in-flight requests.
class SpeedTestClient {
  SpeedTestClient._(this._dio, this.cancelToken, this.viaVpnProxy) {
    // Closing the client also kills a response body that is still streaming.
    cancelToken.whenCancel.then((_) => close());
  }

  final Dio _dio;
  final CancelToken cancelToken;

  /// Whether requests go through the VPN core's local proxy.
  final bool viaVpnProxy;

  bool _closed = false;

  /// Creates a client. With [routeThroughVpnProxy] the requests go through
  /// the VPN core's local proxy, if it accepts connections; otherwise they
  /// go out directly.
  static Future<SpeedTestClient> create({
    required CancelToken cancelToken,
    required bool routeThroughVpnProxy,
    String baseUrl = SpeedMeasurementConfig.baseUrl,
    String proxyHost = SpeedMeasurementConfig.vpnProxyHost,
    int proxyPort = SpeedMeasurementConfig.vpnProxyPort,
  }) async {
    final (:dio, :useProxy) = await openSpeedTestDio(
      routeThroughVpnProxy: routeThroughVpnProxy,
      baseUrl: baseUrl,
      proxyHost: proxyHost,
      proxyPort: proxyPort,
    );
    return SpeedTestClient._(dio, cancelToken, useProxy);
  }

  /// Round-trip time of an empty download, minus the server's processing time.
  Future<Duration> measureLatency(String measurementId) {
    return _retryIfRateLimited(() async {
      final stopwatch = Stopwatch()..start();
      final response = await _dio.get<ResponseBody>(
        '/__down',
        queryParameters: {'bytes': 0, 'measId': measurementId},
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: SpeedMeasurementConfig.latencyTimeout,
        ),
        cancelToken: cancelToken,
      );
      final ttfb = stopwatch.elapsed;
      await response.data!.stream.drain<void>();
      _throwIfCancelled();

      final ping = ttfb - _serverTime(response.headers);
      return ping > const Duration(milliseconds: 1) ? ping : ttfb;
    });
  }

  /// Downloads [bytes] bytes. [onChunk] gets the size of every chunk as it
  /// arrives.
  Future<TransferSample> download(
    int bytes,
    String measurementId, {
    void Function(int chunkBytes)? onChunk,
  }) {
    return _retryIfRateLimited(() async {
      final stopwatch = Stopwatch()..start();
      final response = await _dio.get<ResponseBody>(
        '/__down',
        queryParameters: {'bytes': bytes, 'measId': measurementId},
        options: Options(responseType: ResponseType.stream),
        cancelToken: cancelToken,
      );

      var received = 0;
      await for (final chunk in response.data!.stream) {
        if (cancelToken.isCancelled) break;
        received += chunk.length;
        onChunk?.call(chunk.length);
      }
      final elapsed = stopwatch.elapsed;
      _throwIfCancelled();

      if (received < bytes) {
        throw SpeedTestException(
          'Incomplete download: $received of $bytes bytes',
        );
      }
      return TransferSample(
        bytes: received,
        duration: elapsed - _serverTime(response.headers),
      );
    });
  }

  /// Uploads [payload]. [onSent] gets the number of bytes handed to the
  /// socket since the previous call, and the time since the request started.
  Future<TransferSample> upload(
    Uint8List payload,
    String measurementId, {
    void Function(int sentBytes, Duration sinceStart)? onSent,
  }) {
    return _retryIfRateLimited(() async {
      var reported = 0;
      final stopwatch = Stopwatch()..start();
      final response = await _dio.post<ResponseBody>(
        '/__up',
        queryParameters: {'measId': measurementId},
        data: UploadPayload.chunked(payload),
        options: Options(
          responseType: ResponseType.stream,
          contentType: 'application/octet-stream',
          headers: {Headers.contentLengthHeader: payload.length},
        ),
        cancelToken: cancelToken,
        onSendProgress: (sent, _) {
          if (sent <= reported) return;
          onSent?.call(sent - reported, stopwatch.elapsed);
          reported = sent;
        },
      );
      // The server answers once it has the whole body.
      final elapsed = stopwatch.elapsed;
      await response.data!.stream.drain<void>();
      _throwIfCancelled();

      return TransferSample(bytes: payload.length, duration: elapsed);
    });
  }

  /// Sends the results to Cloudflare's log endpoint, like their web client.
  Future<void> logResults(Map<String, dynamic> data) async {
    try {
      await _dio.post<void>(
        '/__log',
        data: data,
        options: Options(contentType: Headers.jsonContentType),
        cancelToken: cancelToken,
      );
    } catch (e) {
      AppLog.error('Speed test: failed to log results: $e');
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _dio.close(force: true);
  }

  /// Upload body of [bytes] bytes; see [UploadPayload.create].
  static Uint8List createPayload(int bytes) => UploadPayload.create(bytes);

  /// Retries a request once if Cloudflare answers with 429 Too Many Requests.
  Future<T> _retryIfRateLimited<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      final response = e.response;
      if (response?.statusCode != 429 || cancelToken.isCancelled) rethrow;
      await Future<void>.delayed(rateLimitRetryDelay(response!));
      _throwIfCancelled();
      return request();
    }
  }

  void _throwIfCancelled() {
    if (cancelToken.isCancelled) throw const SpeedTestCancelled();
  }

  static Duration _serverTime(Headers headers) =>
      parseServerTime(headers['server-timing']?.join(', '));

  /// Server processing time from Cloudflare's `server-timing` header.
  @visibleForTesting
  static Duration parseServerTime(String? header) =>
      ServerTimeParser.parse(header);
}
