import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/premium/data/api/fresh_token_interceptor.dart';
import 'package:defyx_vpn/features/premium/domain/access_token_source.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/assistant_preferences.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:dio/dio.dart';

/// What the chat asks of the market backend. Every call answers with the
/// whole chat.
abstract interface class AssistantChatApi {
  Future<AssistantChat> load();

  /// Sending the same [requestId] again changes nothing on the server.
  Future<AssistantChat> send(
    String requestId,
    String message, {
    AssistantPreferences preferences = const AssistantPreferences(),
  });

  Future<AssistantChat> feedback(int messageId, {required bool solved});

  /// "Not solved, open a ticket" under the reply to [messageId], with app
  /// [logs] the user chose to attach (already cleaned).
  Future<AssistantChat> openTicket(int? messageId, {String? logs});
}

/// [AssistantChatApi] over HTTP, signed in as the app's customer (a guest
/// account included) with the access token [tokens] keeps fresh. Every
/// message carries [device].
class HttpAssistantChatApi implements AssistantChatApi {
  HttpAssistantChatApi({
    required String baseUrl,
    required AccessTokenSource tokens,
    this.device,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           headers: {
             'Accept': 'application/json',
             'Content-Type': 'application/json',
           },
           connectTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 20),
           sendTimeout: const Duration(seconds: 20),
         ),
       ) {
    _dio.interceptors.add(FreshTokenInterceptor(_dio, tokens));
  }

  final Dio _dio;
  final ChatDevice? device;

  static const _path = '/support/assistant';

  @override
  Future<AssistantChat> load() => _chat(() => _dio.get(_path));

  @override
  Future<AssistantChat> send(
    String requestId,
    String message, {
    AssistantPreferences preferences = const AssistantPreferences(),
  }) => _chat(
    () => _dio.post(
      '$_path/messages',
      data: messageBody(requestId, message, device, preferences),
    ),
  );

  @override
  Future<AssistantChat> feedback(int messageId, {required bool solved}) =>
      _chat(
        () => _dio.post(
          '$_path/messages/$messageId/feedback',
          data: {'solved': solved},
        ),
      );

  @override
  Future<AssistantChat> openTicket(int? messageId, {String? logs}) => _chat(
    () => _dio.post(
      '$_path/tickets',
      data: {
        'messageId': ?messageId,
        if (logs?.isNotEmpty == true) 'logs': logs,
      },
    ),
  );

  Future<AssistantChat> _chat(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final data = (await request()).data;
      return data is Map<String, dynamic>
          ? AssistantChat.fromJson(data)
          : AssistantChat.off;
    } on DioException catch (error) {
      // Why, for the developer console: no message text, no token.
      AppLog.warning(
        'Assistant chat ${error.requestOptions.method} '
        '${error.requestOptions.path} failed: ${error.type.name}, '
        'status ${error.response?.statusCode}',
      );
      throw chatApiError(error);
    }
  }
}

/// A message as `POST /support/assistant/messages` takes it: the device only
/// when the user shares their details.
Map<String, Object> messageBody(
  String requestId,
  String message,
  ChatDevice? device, [
  AssistantPreferences preferences = const AssistantPreferences(),
]) {
  final known = preferences.shareDetails
      ? device?.toJson() ?? const {}
      : const {};
  return {
    'requestId': requestId,
    'message': message,
    if (known.isNotEmpty) 'device': known,
    'shareDetails': preferences.shareDetails,
    'training': preferences.training,
  };
}

/// The server's message when it sent one, with the status for the caller.
/// 503: the chat is switched off.
ApiException chatApiError(DioException error) => ApiException(
  serverMessageFrom(error.response?.data) ?? '',
  statusCode: error.response?.statusCode,
);
