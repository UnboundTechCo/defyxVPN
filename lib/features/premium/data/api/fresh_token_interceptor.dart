import 'package:defyx_vpn/features/premium/domain/access_token_source.dart';
import 'package:dio/dio.dart';

/// Signs each request with the access token in hand, which changes while the
/// app runs, and retries a request the server refused once with a new one.
class FreshTokenInterceptor extends Interceptor {
  FreshTokenInterceptor(this._dio, this._tokens);

  /// Request options for a call sent without a token, such as a sign-in.
  static final withoutToken = Options(extra: const {_withoutToken: true});

  static const _withoutToken = 'premium_without_token';
  static const _retried = 'premium_token_retried';

  final Dio _dio;
  final AccessTokenSource _tokens;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[_withoutToken] == true) {
      options.headers.remove('Authorization');
      return handler.next(options);
    }
    final token = await _tokens.accessToken().catchError((Object _) => '');
    if (token.isNotEmpty) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[_withoutToken] == true ||
        options.extra[_retried] == true ||
        !options.headers.containsKey('Authorization')) {
      return handler.next(err);
    }
    final token = await _tokens.refreshNow().catchError((Object _) => null);
    if (token == null) return handler.next(err);

    options.extra[_retried] = true;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
