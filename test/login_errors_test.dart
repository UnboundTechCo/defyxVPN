import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/premium/api_exception.dart';
import 'package:defyx_vpn/core/premium/api_premium.dart';
import 'package:defyx_vpn/modules/core/core_login.dart';
import 'package:flutter/services.dart';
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
  group('coreLoginToken', () {
    test('returns the token from the core result', () {
      expect(coreLoginToken('{"access_token":"jwt"}'), 'jwt');
    });

    test('throws the exact error the core reports', () {
      expect(
        () => coreLoginToken('{"error":"Invalid login code"}'),
        _apiError('Invalid login code'),
      );
    });

    test('keeps working with a core that returns a bare token', () {
      expect(coreLoginToken('eyJhbGciOiJIUzI1NiJ9.e30.sig'), isNotEmpty);
    });

    test('returns no token when the core gives nothing usable', () {
      expect(coreLoginToken(null), '');
      expect(coreLoginToken(''), '');
      expect(coreLoginToken('{not json'), '');
      expect(coreLoginToken('{"error":"  "}'), '');
    });
  });

  group('serverMessageFrom', () {
    test('reads a message', () {
      expect(
        serverMessageFrom({'message': 'User is suspended', 'statusCode': 403}),
        'User is suspended',
      );
    });

    test('joins a list of messages', () {
      expect(
        serverMessageFrom({
          'message': ['email must be an email', 'password is too short'],
        }),
        'email must be an email\npassword is too short',
      );
    });

    test('reads validation errors, nested ones included', () {
      expect(
        serverMessageFrom([
          {
            'target': {'password': 'secret'},
            'property': 'code',
            'constraints': {
              'isString': 'code must be a string',
              'isNotEmpty': 'code should not be empty',
            },
          },
          {
            'property': 'device',
            'constraints': <String, String>{},
            'children': [
              {
                'property': 'os',
                'constraints': {'isString': 'os must be a string'},
              },
            ],
          },
        ]),
        'code should not be empty\ncode must be a string\nos must be a string',
      );
    });

    test('ignores a bare string body', () {
      expect(serverMessageFrom('<html>bad gateway</html>'), isNull);
    });
  });

  group('errorMessage', () {
    test('shows the message of an API or platform error', () {
      expect(
        errorMessage(const ApiException('Account is inactive'), 'x'),
        'Account is inactive',
      );
      expect(
        errorMessage(
          PlatformException(
            code: 'INVALID_ARGUMENT',
            message: 'code is missing',
          ),
          'x',
        ),
        'code is missing',
      );
    });

    test('falls back for errors without a message for people', () {
      expect(
        errorMessage(StateError('bad state'), 'Login failed'),
        'Login failed',
      );
      expect(
        errorMessage(const ApiException(' '), 'Login failed'),
        'Login failed',
      );
    });
  });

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
