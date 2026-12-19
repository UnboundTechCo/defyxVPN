// The app's logins report the server's own messages, its validation errors
// and plain explanations for bare statuses.

import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingServer {
  late final HttpServer _server;
  int status = 403;
  Object body = const {};

  String get baseUrl => 'http://127.0.0.1:${_server.port}/';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      await utf8.decoder.bind(request).join();
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(body));
      await request.response.close();
    });
  }

  Future<void> close() => _server.close(force: true);
}

Matcher _apiError(String message) => throwsA(
  isA<ApiException>()
      .having((error) => error.message, 'message', message)
      .having((error) => error.toString(), 'toString', message),
);

void main() {
  group('app logins', () {
    late _FailingServer server;
    late PremiumApiService api;

    setUp(() async {
      server = _FailingServer();
      await server.start();
      api = PremiumApiService(baseUrl: server.baseUrl);
    });

    tearDown(() => server.close());

    test('report the server message', () async {
      server
        ..status = 400
        ..body = {'message': 'Account is inactive', 'statusCode': 400};

      await expectLater(
        api.guestModeLoginAndroid('device-1'),
        _apiError('Account is inactive'),
      );
      await expectLater(
        api.loginByApple('code'),
        _apiError('Account is inactive'),
      );
    });

    test('report validation errors', () async {
      server
        ..status = 400
        ..body = [
          {
            'property': 'unique_identifier',
            'constraints': {'isString': 'unique_identifier must be a string'},
          },
        ];

      await expectLater(
        api.guestModeLoginWindows('device-1'),
        _apiError('unique_identifier must be a string'),
      );
    });

    test('report a signed out device', () async {
      server
        ..status = 401
        ..body = {'message': 'This device was signed out', 'statusCode': 401};

      await expectLater(
        api.getBalance(),
        _apiError('This device was signed out'),
      );
    });

    test('explain a status that only repeats its name', () async {
      server
        ..status = 403
        ..body = {'message': 'Forbidden', 'statusCode': 403};

      await expectLater(api.loginByApple('code'), _apiError('Access denied.'));
    });

    test('name the status when the server says nothing', () async {
      server
        ..status = 429
        ..body = 'slow down';

      await expectLater(
        api.guestModeLoginLinux('device-1'),
        _apiError('The server answered with status 429.'),
      );
    });

    test('report a server error without the raw response', () async {
      server
        ..status = 500
        ..body = {'statusCode': 500};

      await expectLater(
        api.guestModeLoginApple('device-1'),
        _apiError('Server error. Please try again later.'),
      );
    });
  });
}
