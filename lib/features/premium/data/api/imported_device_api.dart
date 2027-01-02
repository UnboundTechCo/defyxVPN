import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:dio/dio.dart';

/// Counts this device among those of the account a config belongs to. Without
/// a sign-in, as whoever imports a file may have no account: the config's own
/// link shows that the device has it.
class ImportedDeviceApi {
  ImportedDeviceApi(String baseUrl)
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: _patience,
          receiveTimeout: _patience,
          sendTimeout: _patience,
        ),
      );

  static const _patience = Duration(seconds: 30);

  final Dio _dio;

  /// Registers [device] for [subscriptionId], or checks the entry [countedAs]
  /// it got before. Null without an answer to go by, such as offline or from
  /// an older backend.
  Future<ImportedDeviceAnswer?> register({
    required String subscriptionId,
    required String link,
    required Map<String, String> device,
    int? countedAs,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '/subscription/imported-device',
        data: {
          'subscription_id': subscriptionId,
          'link': link,
          ...device,
          'login_device_id': ?countedAs,
        },
      );
      final body = response.data;
      if (body is! Map) return const DeviceCounted(null);
      final id = body['login_device_id'];
      final methods = body['flowLine'];
      return DeviceCounted(
        id is int ? id : null,
        methods: [
          if (methods is List) ...methods.whereType<Map<String, dynamic>>(),
        ],
      );
    } on DioException catch (e) {
      // Nothing else of it: the request holds the link.
      AppLog.debug(
        'Imported device not counted: ${e.response?.statusCode ?? e.type}',
      );
      return _refusal(e.response?.data);
    }
  }

  static ImportedDeviceAnswer? _refusal(Object? body) =>
      switch (body is Map ? body['code'] : null) {
        'DEVICE_LIMIT_REACHED' => const DeviceLimitReached(),
        'DEVICE_REMOVED' => const DeviceRemoved(),
        _ => null,
      };
}
