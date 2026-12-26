import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:dio/dio.dart';

/// The support form at the market backend. Every call answers with the
/// whole desk.
abstract interface class SupportDeskApi {
  /// [SupportDesk.off] from a server that doesn't have the form yet.
  Future<SupportDesk> load();

  /// What they forgot, or their reply, on the ticket [ticketId].
  Future<SupportDesk> write(int ticketId, String message);

  /// "Solved": closes the ticket support answered.
  Future<SupportDesk> solved(int ticketId);
}

/// [SupportDeskApi] over HTTP, through a client that signs its requests as
/// the app's customer.
class HttpSupportDeskApi implements SupportDeskApi {
  HttpSupportDeskApi(this._dio);

  final Dio _dio;

  static const _path = '/support/desk';

  @override
  Future<SupportDesk> load() => _desk('GET', _path);

  @override
  Future<SupportDesk> write(int ticketId, String message) =>
      _desk('POST', '$_path/tickets/$ticketId/messages', {'message': message});

  @override
  Future<SupportDesk> solved(int ticketId) =>
      _desk('POST', '$_path/tickets/$ticketId/solved');

  Future<SupportDesk> _desk(String method, String path, [Object? body]) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: const {'channel': 'app'},
        options: Options(method: method),
      );
      final data = response.data;
      return data is Map<String, dynamic>
          ? SupportDesk.fromJson(data)
          : SupportDesk.off;
    } on DioException catch (error) {
      throw supportApiError(error, 'Support form');
    }
  }
}
