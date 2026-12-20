import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:dio/dio.dart';

/// The backend's refresh-token routes. Their timeouts are short: on a bad
/// network a refresh gives up quickly and the token in hand is used as it is.
class SessionTokenApi {
  SessionTokenApi({required String baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          connectTimeout: _timeout,
          receiveTimeout: _timeout,
          sendTimeout: _timeout,
        ),
      );

  static const _timeout = Duration(seconds: 8);

  final Dio _dio;

  /// New tokens for [refreshToken], which stops working.
  Future<SignInTokens> refresh(String refreshToken) =>
      _tokens('/auth/token/refresh', {'refresh_token': refreshToken});

  /// Refresh-mode tokens for a long-lived [accessToken] from an earlier
  /// sign-in, which keeps working until it expires.
  Future<SignInTokens> exchange(String accessToken) =>
      _tokens('/auth/token/exchange', {'access_token': accessToken});

  /// Signs the session of [refreshToken] out.
  Future<void> revoke(String refreshToken) => _dio.post<void>(
    '/auth/token/revoke',
    data: {'refresh_token': refreshToken},
  );

  Future<SignInTokens> _tokens(String path, Map<String, String> body) async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: body);
    final tokens = SignInTokens.fromJson(response.data ?? const {});
    if (tokens.accessToken.isEmpty || tokens.refreshToken == null) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 0,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return tokens;
  }
}

/// The status a failed call got from the server; null when it got no answer.
int? statusOf(Object error) =>
    error is DioException ? error.response?.statusCode : null;
