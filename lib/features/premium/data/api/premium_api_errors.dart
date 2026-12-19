import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:dio/dio.dart';

/// The message the backend sent with [error], unless it only repeats the
/// HTTP reason phrase.
String? _serverMessage(DioException error) {
  final message = serverMessageFrom(error.response?.data);
  final reason = error.response?.statusMessage?.trim().toLowerCase();
  return message == null || message.toLowerCase() == reason ? null : message;
}

/// The exception a premium API call throws for [error]: the server's
/// message when it sent one, else a fixed one for the status or failure.
ApiException premiumApiError(DioException error) => ApiException(
  _serverMessage(error) ?? _fallbackMessage(error),
  statusCode: error.response?.statusCode,
);

String _fallbackMessage(DioException error) {
  final status = error.response?.statusCode;
  switch (status) {
    case 401:
      return 'Token expired. Please log in again.';
    case 403:
      return 'Access denied.';
    case 404:
      return 'Resource not found.';
    case 500:
      return 'Server error. Please try again later.';
  }
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return 'Connection timeout. Please check your connection.';
    case DioExceptionType.connectionError:
      return 'Connection error. Please check your network.';
    default:
      break;
  }
  if (status != null) return 'The server answered with status $status.';
  return 'Something went wrong. Please try again.';
}
