import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:dio/dio.dart';

/// What the chat asks of the market backend. Every call answers with the
/// whole chat.
abstract interface class AssistantChatApi {
  Future<AssistantChat> load();

  /// Sending the same [requestId] again changes nothing on the server.
  Future<AssistantChat> send(String requestId, String message);

  Future<AssistantChat> feedback(int messageId, {required bool solved});

  /// "Not solved, open a ticket" under the reply to [messageId].
  Future<AssistantChat> openTicket(int? messageId);
}

/// [AssistantChatApi] over HTTP, signed in as the app's customer (a guest
/// account included). Every message carries [device].
class HttpAssistantChatApi implements AssistantChatApi {
  HttpAssistantChatApi({
    required String baseUrl,
    required String token,
    this.device,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           headers: {
             'Accept': 'application/json',
             'Content-Type': 'application/json',
             'Authorization': 'Bearer $token',
           },
           connectTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 20),
           sendTimeout: const Duration(seconds: 20),
         ),
       );

  final Dio _dio;
  final ChatDevice? device;

  static const _path = '/support/assistant';

  @override
  Future<AssistantChat> load() => _chat(() => _dio.get(_path));

  @override
  Future<AssistantChat> send(String requestId, String message) => _chat(
    () => _dio.post(
      '$_path/messages',
      data: messageBody(requestId, message, device),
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
  Future<AssistantChat> openTicket(int? messageId) => _chat(
    () => _dio.post(
      '$_path/tickets',
      data: {if (messageId != null) 'messageId': messageId},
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

/// A message as `POST /support/assistant/messages` takes it.
Map<String, Object> messageBody(
  String requestId,
  String message,
  ChatDevice? device,
) {
  final known = device?.toJson() ?? const {};
  return {
    'requestId': requestId,
    'message': message,
    if (known.isNotEmpty) 'device': known,
  };
}

/// The server's message when it sent one, with the status for the caller.
/// 503: the chat is switched off.
ApiException chatApiError(DioException error) => ApiException(
  serverMessageFrom(error.response?.data) ?? '',
  statusCode: error.response?.statusCode,
);
