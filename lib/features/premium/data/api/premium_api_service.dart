import 'dart:io';

import 'package:defyx_vpn/features/premium/data/api/fresh_token_interceptor.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_errors.dart';
import 'package:defyx_vpn/features/premium/data/dtos/balance_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/login_response_dto.dart';
import 'package:defyx_vpn/features/premium/domain/access_token_source.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Premium backend API service using Dio
class PremiumApiService {
  late final Dio _dio;
  final String baseUrl;
  final String? token;

  /// Signs requests with [tokens] when given (the app), else with [token].
  PremiumApiService({
    required this.baseUrl,
    this.token,
    AccessTokenSource? tokens,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null && token!.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );
    if (tokens != null) {
      _dio.interceptors.add(FreshTokenInterceptor(_dio, tokens));
    }
  }

  /// Runs [request], turning a Dio failure into the [ApiException] the
  /// callers show.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw premiumApiError(e);
    }
  }

  /// Get user balance
  Future<BalanceResponse> getBalance() => _guard(() async {
    final response = await _dio.get('/customer/telegram-balance/');
    return BalanceResponse.fromJson(response.data as Map<String, dynamic>);
  });

  /// Get available VPN configs
  Future<List<PlansResponse>> getConfigs() => _guard(() async {
    final response = await _dio.get('/subscription-plan/featured');
    final data = response.data["data"];
    if (data is! List) return [];
    return data
        .map((item) => PlansResponse.fromJson(item as Map<String, dynamic>))
        .toList();
  });

  /// Buys plan [planId] from the balance, for [devices] when the plan is sold
  /// per device; without it the whole plan.
  Future<void> subscribeToPlan(int planId, String timezone, {int? devices}) =>
      _guard(() async {
        final response = await _dio.post(
          '/subscription/subscribe-app-with-balance/',
          data: {
            'subscription_plan_id': planId,
            'timezone': timezone,
            'devices': ?devices,
          },
        );
        if (response.statusCode != 201) {
          throw Exception('Failed to subscribe to the plan.');
        }
      });

  Future<void> deleteAccount() =>
      _guard(() => _dio.post("/customer/delete-account"));

  Future<Response<Map<String, dynamic>>> verifyAndCredit(
    PurchaseDetails purchase,
  ) => _dio.post<Map<String, dynamic>>(
    '/iap/verify',
    data: <String, dynamic>{
      // macOS buys through the App Store too, so its receipts go as 'ios'.
      'platform': Platform.isAndroid ? 'android' : 'ios',
      'product_id': purchase.productID,
      'verification_data': purchase.verificationData.serverVerificationData,
    },
  );

  Future<LoginResponse> loginByApple(
    String authorizationCode, {
    String? deviceId,
    String? deviceName,
  }) => _guard(() async {
    final response = await _dio.post(
      '/auth/customer/apple/login',
      data: {
        'authorization_code': authorizationCode,
        'device_id': ?deviceId,
        'os': Platform.operatingSystem,
        'device_name': ?deviceName,
        ...refreshTokenMode,
      },
      options: FreshTokenInterceptor.withoutToken,
    );
    if (response.statusCode != 201) {
      throw const ApiException('Failed to login by Apple.');
    }
    return LoginResponse.fromJson(response.data as Map<String, dynamic>);
  });

  Future<LoginResponse> guestModeLoginApple(String id, {String? deviceName}) =>
      _guestModeLogin('apple', id, deviceName);

  Future<LoginResponse> guestModeLoginAndroid(
    String id, {
    String? deviceName,
  }) => _guestModeLogin('android', id, deviceName);

  Future<LoginResponse> guestModeLoginWindows(
    String id, {
    String? deviceName,
  }) => _guestModeLogin('windows', id, deviceName);

  Future<LoginResponse> guestModeLoginLinux(String id, {String? deviceName}) =>
      _guestModeLogin('linux', id, deviceName);

  /// Signs in to the guest account of device [uniqueIdentifier] through
  /// [platform]'s endpoint.
  Future<LoginResponse> _guestModeLogin(
    String platform,
    String uniqueIdentifier,
    String? deviceName,
  ) => _guard(() async {
    final response = await _dio.post(
      '/auth/customer/$platform/guest',
      data: {
        'unique_identifier': uniqueIdentifier,
        'os': Platform.operatingSystem,
        'device_name': ?deviceName,
        ...refreshTokenMode,
      },
      options: FreshTokenInterceptor.withoutToken,
    );
    if (response.statusCode != 201) {
      throw const ApiException('Failed to login in guest mode.');
    }
    return LoginResponse.fromJson(response.data as Map<String, dynamic>);
  });

  /// What is left of the subscription with [link].
  Future<SubscriptionUsageResponse> getSubscriptionUsage(String link) =>
      _usage('/subscription/usage-link/${Uri.encodeComponent(link)}');

  /// What is left of subscription [id], over all of its locations.
  Future<SubscriptionUsageResponse> getPlanUsage(int id) =>
      _usage('/subscription/$id/usage');

  Future<SubscriptionUsageResponse> _usage(String path) => _guard(() async {
    final response = await _dio.get(path);
    return SubscriptionUsageResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  });

  Future<void> transferServer(String link) => _guard(
    () => _dio.patch('/subscription/transfer-server', data: {'link': link}),
  );
}
