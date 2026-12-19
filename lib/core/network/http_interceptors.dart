import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Passes requests and responses through, and prints failed requests in
/// debug builds.
Interceptor errorLoggingInterceptor() {
  return InterceptorsWrapper(
    onRequest: (options, handler) {
      return handler.next(options);
    },
    onResponse: (response, handler) {
      return handler.next(response);
    },
    onError: (error, handler) {
      _logError(error);
      return handler.next(error);
    },
  );
}

/// Log error details (only in debug mode)
void _logError(DioException error) {
  if (kDebugMode) {
    AppLog.debug('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    AppLog.error(
      '❌ ERROR [${error.response?.statusCode}] => ${error.requestOptions.uri}',
    );
    AppLog.error('Type: ${error.type}');
    AppLog.error('Message: ${error.message}');
    if (error.response != null) {
      AppLog.error('Response: ${error.response?.data}');
    }
    AppLog.debug('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }
}
