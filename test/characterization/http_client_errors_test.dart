// Characterization: pins how HttpClient turns Dio failures into exceptions,
// so splitting http_client.dart can't change the types or messages callers
// see. Drives the public API only; the network is a fake adapter.
import 'dart:convert';
import 'dart:typed_data';

import 'package:defyx_vpn/core/network/http_client.dart';
import 'package:defyx_vpn/core/network/network_exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [status] and [body], or throws what [fail]
/// builds from the request.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({this.status = 200, this.body = const {}, this.fail});

  final int status;
  final Map<String, dynamic> body;
  final DioException Function(RequestOptions options)? fail;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    final failure = fail?.call(options);
    if (failure != null) throw failure;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

HttpClient _client(_FakeAdapter adapter) =>
    HttpClient(baseUrl: 'https://api.test')..dio.httpClientAdapter = adapter;

Future<Object> _errorOf(Future<void> Function() call) async {
  try {
    await call();
  } catch (error) {
    return error;
  }
  fail('expected the call to throw');
}

void main() {
  group('HttpClient defaults', () {
    test('JSON headers, 30s timeouts, below 500 counts as a response', () {
      final options = HttpClient().dio.options;
      expect(options.baseUrl, '');
      expect(options.headers['Accept'], 'application/json');
      expect(options.connectTimeout, const Duration(seconds: 30));
      expect(options.receiveTimeout, const Duration(seconds: 30));
      expect(options.sendTimeout, const Duration(seconds: 30));
      expect(options.responseType, ResponseType.json);
      expect(options.validateStatus(499), isTrue);
      expect(options.validateStatus(500), isFalse);
      expect(options.validateStatus(null), isFalse);
    });
  });

  group('HttpClient responses', () {
    test('a 4xx is returned, not thrown', () async {
      final client = _client(_FakeAdapter(status: 404, body: {'a': 1}));
      final response = await client.get<Map<String, dynamic>>('/x');
      expect(response.statusCode, 404);
      expect(response.data, {'a': 1});
    });

    test('every verb reaches the adapter with its method', () async {
      final adapter = _FakeAdapter();
      final client = _client(adapter);
      await client.post<dynamic>('/p', data: {'k': 'v'});
      expect(adapter.lastRequest!.method, 'POST');
      await client.put<dynamic>('/p');
      expect(adapter.lastRequest!.method, 'PUT');
      await client.patch<dynamic>('/p');
      expect(adapter.lastRequest!.method, 'PATCH');
      await client.delete<dynamic>('/p');
      expect(adapter.lastRequest!.method, 'DELETE');
      expect(adapter.lastRequest!.uri.toString(), 'https://api.test/p');
    });
  });

  group('HttpClient error mapping', () {
    final cases = <String, (int, Type, String)>{
      'Service unavailable': (503, ServerException, 'Service unavailable: x'),
      'Server error': (500, ServerException, 'Server error: x'),
      'other 5xx': (502, NetworkException, 'HTTP Error 502: x'),
    };
    for (final MapEntry(key: name, value: (status, type, message))
        in cases.entries) {
      test('$name ($status)', () async {
        final client = _client(
          _FakeAdapter(status: status, body: {'message': 'x'}),
        );
        final error = await _errorOf(() => client.get<dynamic>('/x'));
        expect(error.runtimeType, type);
        expect(error.toString(), message);
      });
    }

    final types = <DioExceptionType, String>{
      DioExceptionType.connectionTimeout:
          'Connection timeout. Please check your internet connection.',
      DioExceptionType.sendTimeout:
          'Send timeout. The request took too long to send.',
      DioExceptionType.receiveTimeout:
          'Receive timeout. The server took too long to respond.',
      DioExceptionType.cancel: 'Request was cancelled.',
      DioExceptionType.connectionError:
          'Connection error. Please check your internet connection.',
      DioExceptionType.unknown: 'An unknown error occurred: boom',
      DioExceptionType.badCertificate: 'An unexpected error occurred.',
    };
    for (final MapEntry(key: type, value: message) in types.entries) {
      test('${type.name} becomes a NetworkException', () async {
        final client = _client(
          _FakeAdapter(
            fail: (options) => DioException(
              requestOptions: options,
              type: type,
              message: 'boom',
            ),
          ),
        );
        final error = await _errorOf(() => client.post<dynamic>('/x'));
        expect(error, isA<NetworkException>());
        expect(error.runtimeType, NetworkException);
        expect(error.toString(), message);
      });
    }

    test('status codes map to their exception types', () async {
      final expected = <int, (Type, String)>{
        400: (BadRequestException, 'Bad request: m'),
        401: (UnauthorizedException, 'Unauthorized: m'),
        403: (ForbiddenException, 'Forbidden: m'),
        404: (NotFoundException, 'Not found: m'),
      };
      for (final MapEntry(key: status, value: (type, message))
          in expected.entries) {
        final client = _client(
          _FakeAdapter(
            fail: (options) => DioException.badResponse(
              statusCode: status,
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: status,
                data: {'message': 'm'},
              ),
            ),
          ),
        );
        final error = await _errorOf(() => client.get<dynamic>('/x'));
        expect(error.runtimeType, type, reason: '$status');
        expect(error.toString(), message, reason: '$status');
      }
    });

    test('a failed connectivity check returns false', () async {
      final client = _client(_FakeAdapter(status: 500));
      expect(await client.checkConnectivity(), isFalse);
      expect(
        await _client(_FakeAdapter(status: 204)).checkConnectivity(),
        isTrue,
      );
    });
  });
}
