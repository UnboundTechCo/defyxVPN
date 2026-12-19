import 'dart:io';

import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:dio/dio.dart';

/// How long to wait before retrying a 429: the server's Retry-After, capped,
/// or the default delay.
Duration rateLimitRetryDelay(Response<dynamic> response) {
  final seconds = int.tryParse(
    response.headers.value(HttpHeaders.retryAfterHeader) ?? '',
  );
  if (seconds == null) return SpeedMeasurementConfig.rateLimitRetryDelay;
  final delay = Duration(seconds: seconds);
  return delay > SpeedMeasurementConfig.maxRateLimitRetryDelay
      ? SpeedMeasurementConfig.maxRateLimitRetryDelay
      : delay;
}
