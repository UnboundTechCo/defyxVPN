import 'package:defyx_vpn/features/premium/data/api/premium_api_errors.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final _request = RequestOptions(path: '/');

String _message(int? status, {Object? data, DioExceptionType? type}) =>
    premiumApiError(
      DioException(
        requestOptions: _request,
        type: type ?? DioExceptionType.badResponse,
        response: status == null
            ? null
            : Response(
                requestOptions: _request,
                statusCode: status,
                data: data,
              ),
      ),
    ).toString();

void main() {
  test('status codes map to their messages', () {
    expect(_message(401), 'Exception: Token expired. Please log in again.');
    expect(_message(404), 'Exception: Resource not found.');
    expect(_message(404, data: {'message': 'No plan'}), 'Exception: No plan');
    expect(_message(403, data: {}), 'Exception: Access denied.');
    // As before: a 403 without a JSON body fails on the missing map.
    expect(() => _message(403), throwsNoSuchMethodError);
    expect(_message(403, data: {'message': 'Banned'}), 'Exception: Banned');
  });

  test('a 500 keeps its old generic message', () {
    expect(_message(500), startsWith('Exception: An error occurred: '));
  });

  test('timeouts and connection errors', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    ]) {
      expect(
        _message(null, type: type),
        'Exception: Connection timeout. Please check your connection.',
      );
    }
    expect(
      _message(null, type: DioExceptionType.connectionError),
      'Exception: Connection error. Please check your network.',
    );
  });
}
