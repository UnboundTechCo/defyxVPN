import 'package:defyx_vpn/features/premium/data/api/fresh_token_interceptor.dart';
import 'package:defyx_vpn/features/premium/domain/access_token_source.dart';
import 'package:dio/dio.dart';

/// A client for the premium backend whose requests carry the access token
/// [tokens] keeps fresh; one the server refuses is retried once with a new
/// token. For other features that call the backend as the signed-in user.
Dio sessionDio(BaseOptions options, AccessTokenSource tokens) {
  final dio = Dio(options);
  dio.interceptors.add(FreshTokenInterceptor(dio, tokens));
  return dio;
}
