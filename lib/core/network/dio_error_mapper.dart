import 'package:defyx_vpn/core/network/network_exceptions.dart';
import 'package:dio/dio.dart';

/// Turns a failed Dio request into the app's NetworkException family.
abstract final class DioErrorMapper {
  /// Handle Dio errors and convert them to meaningful exceptions
  static Exception map(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return NetworkException(
          'Connection timeout. Please check your internet connection.',
        );

      case DioExceptionType.sendTimeout:
        return NetworkException(
          'Send timeout. The request took too long to send.',
        );

      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'Receive timeout. The server took too long to respond.',
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(error);

      case DioExceptionType.cancel:
        return NetworkException('Request was cancelled.');

      case DioExceptionType.connectionError:
        return NetworkException(
          'Connection error. Please check your internet connection.',
        );

      case DioExceptionType.unknown:
        return NetworkException('An unknown error occurred: ${error.message}');

      default:
        return NetworkException('An unexpected error occurred.');
    }
  }

  /// Handle bad response errors (4xx, 5xx status codes)
  static Exception _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = error.response?.data?['message'] ?? error.message;

    switch (statusCode) {
      case 400:
        return BadRequestException('Bad request: $message');
      case 401:
        return UnauthorizedException('Unauthorized: $message');
      case 403:
        return ForbiddenException('Forbidden: $message');
      case 404:
        return NotFoundException('Not found: $message');
      case 500:
        return ServerException('Server error: $message');
      case 503:
        return ServerException('Service unavailable: $message');
      default:
        return NetworkException('HTTP Error $statusCode: $message');
    }
  }
}
