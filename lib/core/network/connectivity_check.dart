import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:dio/dio.dart';

/// Whether Google's generate_204 answers through [dio]: the internet is
/// reachable. Never throws.
Future<bool> checkInternetReachable(Dio dio) async {
  try {
    final response = await dio.get(
      'https://www.google.com/generate_204',
      options: Options(
        responseType: ResponseType.bytes,
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        validateStatus: (status) => status == 204 || status == 200,
      ),
    );
    return response.statusCode == 204 || response.statusCode == 200;
  } catch (e) {
    AppLog.error('Network connectivity check failed: $e');
    return false;
  }
}
