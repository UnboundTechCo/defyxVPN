import 'dart:io';

import 'package:defyx_vpn/common/dtos/balance_dto.dart';
import 'package:defyx_vpn/common/dtos/plans_dto.dart';
import 'package:defyx_vpn/common/dtos/login_response_dto.dart';
import 'package:defyx_vpn/common/dtos/subscription_usage_dto.dart';
import 'package:defyx_vpn/core/data/local/remote/api/flowline_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/core/data/local/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/data/local/secure_storage/secure_storage_const.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Provider for the Telegram API service
final premiumApiServiceProvider =
    AsyncNotifierProvider<PremiumApiServiceNotifier, PremiumApiService>(
      PremiumApiServiceNotifier.new,
    );

/// Notifier that manages the PremiumApiService instance
class PremiumApiServiceNotifier extends AsyncNotifier<PremiumApiService> {
  @override
  Future<PremiumApiService> build() async {
    final storage = ref.read(secureStorageProvider);
    String baseUrl = "";
    final flowlineSettings = await ref
        .read(flowlineServiceProvider)
        .getSavedFlowlineSettings();
    if (flowlineSettings != null && flowlineSettings.baseUrls.isNotEmpty) {
      baseUrl = flowlineSettings.baseUrls.first;
    } else {
      baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    }

    final token = await storage.read(premiumTokenKey);

    return PremiumApiService(baseUrl: baseUrl, token: token);
  }
}

/// Premium backend API service using Dio
class PremiumApiService {
  late final Dio _dio;
  final String baseUrl;
  final String? token;

  PremiumApiService({required this.baseUrl, this.token}) {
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

    _setupInterceptors();
  }

  /// Setup interceptors for error handling
  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          // Handle 401 - token expired
          // This can be handled at the calling layer
          return handler.next(error);
        },
      ),
    );
  }

  /// Get user balance
  Future<BalanceResponse> getBalance() async {
    try {
      final response = await _dio.get('/customer/telegram-balance/');
      return BalanceResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get available VPN configs
  Future<List<PlansResponse>> getConfigs() async {
    try {
      final response = await _dio.get('/subscription-plan/featured');
      final data = response.data["data"];

      if (data is List) {
        return data
            .map((item) => PlansResponse.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> subscribeToPlan(int planId, String timezone) async {
    try {
      final response = await _dio.post(
        '/subscription/subscribe-app-with-balance/',
        data: {'subscription_plan_id': planId, 'timezone': timezone},
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to subscribe to the plan.');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _dio.post("/customer/delete-account");
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<Map<String, dynamic>>> verifyAndCredit(
    PurchaseDetails purchase,
  ) async {
    final proof = purchase.verificationData.serverVerificationData;

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/iap/verify',
        data: <String, dynamic>{
          // macOS buys through the App Store too, so its receipts go as 'ios'.
          'platform': Platform.isAndroid ? 'android' : 'ios',
          'product_id': purchase.productID,
          'verification_data': proof,
        },
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

  Future<LoginResponse> loginByApple(String authorizationCode) async {
    try {
      final response = await _dio.post(
        '/auth/customer/apple/login',
        data: {'authorization_code': authorizationCode},
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to login by Apple.');
      }

      return LoginResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<LoginResponse> guestModeLoginApple(String uniqueIdentifier) =>
      _guestModeLogin('/auth/customer/apple/guest', uniqueIdentifier);

  Future<LoginResponse> guestModeLoginAndroid(String uniqueIdentifier) =>
      _guestModeLogin('/auth/customer/android/guest', uniqueIdentifier);

  Future<LoginResponse> guestModeLoginWindows(String uniqueIdentifier) =>
      _guestModeLogin('/auth/customer/windows/guest', uniqueIdentifier);

  Future<LoginResponse> guestModeLoginLinux(String uniqueIdentifier) =>
      _guestModeLogin('/auth/customer/linux/guest', uniqueIdentifier);

  Future<LoginResponse> _guestModeLogin(
    String path,
    String uniqueIdentifier,
  ) async {
    try {
      final response = await _dio.post(
        path,
        data: {'unique_identifier': uniqueIdentifier},
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to login in guest mode.');
      }

      return LoginResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<SubscriptionUsageResponse> getSubscriptionUsage(String link) async {
    try {
      final response = await _dio.get(
        '/subscription/usage-link/${Uri.encodeComponent(link)}',
      );
      return SubscriptionUsageResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> transferServer(String link) async {
    try {
      await _dio.patch('/subscription/transfer-server', data: {'link': link});
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String? _serverMessage(DioException error) {
    final data = error.response?.data;
    final message = data is Map ? data['message'] : null;
    return message is String && message.isNotEmpty ? message : null;
  }

  Exception _handleError(DioException error) {
    if (error.response?.statusCode == 401) {
      return Exception('Token expired. Please log in again.');
    } else if (error.response?.statusCode == 404) {
      return Exception(_serverMessage(error) ?? 'Resource not found.');
    } else if (error.response?.statusCode == 500) {
    } else if (error.response?.statusCode == 403) {
      return Exception(error.response?.data['message'] ?? 'Access denied.');
    } else if (error.response?.statusCode == 500) {
      return Exception('Server error. Please try again later.');
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return Exception('Connection timeout. Please check your connection.');
    } else if (error.type == DioExceptionType.connectionError) {
      return Exception('Connection error. Please check your network.');
    }
    return Exception('An error occurred: ${error.response}');
  }
}
