import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/assistant_preferences.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:dio/dio.dart';

/// What the chat asks of the market backend. Every call answers with the
/// whole chat.
abstract interface class AssistantChatApi {
  Future<AssistantChat> load();

  /// Sending the same [requestId] again changes nothing on the server.
  /// [form]: what the person picked in the support form first.
  Future<AssistantChat> send(
    String requestId,
    String message, {
    AssistantPreferences preferences = const AssistantPreferences(),
    ChatForm? form,
  });

  Future<AssistantChat> feedback(int messageId, {required bool solved});

  /// "Not solved, open a ticket" under the reply to [messageId], with app
  /// [logs] the user chose to attach (already cleaned) and the app's
  /// [settings] in words, both for staff only. [waits]: the ticket follows
  /// the support form's turns.
  Future<AssistantChat> openTicket(
    int? messageId, {
    String? logs,
    String? settings,
    bool waits = false,
  });
}

/// [AssistantChatApi] over HTTP, through [_dio]: a client that signs its
/// requests as the app's customer (a guest account included), built with
/// [options]. Every message carries [device].
class HttpAssistantChatApi implements AssistantChatApi {
  HttpAssistantChatApi(this._dio, {this.device});

  /// The settings of the client the chat goes through.
  static BaseOptions options(String baseUrl) => BaseOptions(
    baseUrl: baseUrl,
    headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 20),
  );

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
    ChatForm? form,
  }) => _chat(
    () => _dio.post(
      '$_path/messages',
      data: messageBody(requestId, message, device, preferences, form),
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
  Future<AssistantChat> openTicket(
    int? messageId, {
    String? logs,
    String? settings,
    bool waits = false,
  }) => _chat(
    () => _dio.post(
      '$_path/tickets',
      data: {
        'messageId': ?messageId,
        if (logs?.isNotEmpty == true) 'logs': logs,
        if (settings?.isNotEmpty == true) 'settings': settings,
        if (waits) 'waits': true,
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
      throw supportApiError(error, 'Assistant chat');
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
  ChatForm? form,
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
    if (form != null) 'form': form.toJson(),
  };
}

/// The server's message when it sent one, with the status and its code for
/// the caller. 503: the chat is switched off.
ApiException chatApiError(DioException error) {
  final body = error.response?.data;
  final code = body is Map ? body['code'] : null;
  return ApiException(
    serverMessageFrom(body) ?? '',
    statusCode: error.response?.statusCode,
    code: code is String ? code : null,
  );
}

/// [chatApiError], and why in the developer console: no message text, no
/// token.
ApiException supportApiError(DioException error, String what) {
  AppLog.warning(
    '$what ${error.requestOptions.method} ${error.requestOptions.path} '
    'failed: ${error.type.name}, status ${error.response?.statusCode}',
  );
  return chatApiError(error);
}
