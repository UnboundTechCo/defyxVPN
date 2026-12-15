import 'package:dio/dio.dart';

/// The message the backend sent with [error], if any.
String? _serverMessage(DioException error) {
  final data = error.response?.data;
  final message = data is Map ? data['message'] : null;
  return message is String && message.isNotEmpty ? message : null;
}

/// The exception a premium API call throws for [error].
///
/// Kept as it was: the first 500 branch is empty, so a 500 ends in the
/// generic "An error occurred" message, not the server-error one; and a 403
/// without a JSON body throws NoSuchMethodError.
Exception premiumApiError(DioException error) {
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
