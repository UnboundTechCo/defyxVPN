import 'package:defyx_vpn/features/premium/data/api/premium_api_errors.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final _request = RequestOptions(path: '/');

String _message(
  int? status, {
  Object? data,
  DioExceptionType? type,
  String? reason,
}) => premiumApiError(
  DioException(
    requestOptions: _request,
    type: type ?? DioExceptionType.badResponse,
    response: status == null
        ? null
        : Response(
            requestOptions: _request,
            statusCode: status,
            statusMessage: reason,
            data: data,
          ),
  ),
).toString();

void main() {
  test('status codes map to their messages', () {
    expect(_message(401), 'Token expired. Please log in again.');
    expect(_message(404), 'Resource not found.');
    expect(_message(404, data: {'message': 'No plan'}), 'No plan');
    expect(_message(403, data: {}), 'Access denied.');
    expect(_message(403), 'Access denied.');
    expect(_message(403, data: 'Forbidden'), 'Access denied.');
    expect(_message(403, data: {'message': 'Banned'}), 'Banned');
  });

  test('a 500 is reported as a server error', () {
    expect(_message(500), 'Server error. Please try again later.');
  });

  test('other responses name their status', () {
    expect(_message(418), 'The server answered with status 418.');
    expect(_message(null), 'Something went wrong. Please try again.');
  });

  test('a server message that only repeats the reason phrase is dropped', () {
    expect(
      _message(404, data: {'message': 'Not Found'}, reason: 'Not Found'),
      'Resource not found.',
    );
  });

  test('the status code travels with the exception', () {
    final error = premiumApiError(
      DioException(
        requestOptions: _request,
        response: Response(requestOptions: _request, statusCode: 409),
      ),
    );
    expect(error.statusCode, 409);
  });

  test('timeouts and connection errors', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    ]) {
      expect(
        _message(null, type: type),
        'Connection timeout. Please check your connection.',
      );
    }
    expect(
      _message(null, type: DioExceptionType.connectionError),
      'Connection error. Please check your network.',
    );
  });
}
