import 'package:defyx_vpn/core/network/dio_error_mapper.dart';
import 'package:defyx_vpn/core/network/network_exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: '/x');

  DioException failure(DioExceptionType type, {int? status, Object? data}) =>
      DioException(
        requestOptions: request,
        type: type,
        message: 'boom',
        response: status == null
            ? null
            : Response(requestOptions: request, statusCode: status, data: data),
      );

  test('timeouts and connection errors say what went wrong', () {
    expect(
      DioErrorMapper.map(
        failure(DioExceptionType.connectionTimeout),
      ).toString(),
      'Connection timeout. Please check your internet connection.',
    );
    expect(
      DioErrorMapper.map(failure(DioExceptionType.cancel)).toString(),
      'Request was cancelled.',
    );
    expect(
      DioErrorMapper.map(failure(DioExceptionType.unknown)).toString(),
      'An unknown error occurred: boom',
    );
  });

  test('bad responses map to an exception per status', () {
    Exception bad(int status) => DioErrorMapper.map(
      failure(
        DioExceptionType.badResponse,
        status: status,
        data: {'message': 'nope'},
      ),
    );
    expect(bad(400), isA<BadRequestException>());
    expect(bad(401), isA<UnauthorizedException>());
    expect(bad(403), isA<ForbiddenException>());
    expect(bad(404).toString(), 'Not found: nope');
    expect(bad(503).toString(), 'Service unavailable: nope');
    expect(bad(418).toString(), 'HTTP Error 418: nope');
  });
}
