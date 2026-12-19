// Login errors: the core's login answer, the server's messages and what
// the user is shown.

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/vpn/data/core_login.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
