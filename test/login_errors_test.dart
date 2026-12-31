// Login errors: the core's login answer, the server's messages and what
// the user is shown.

import 'dart:ui';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/login_error_text.dart';
import 'package:defyx_vpn/features/vpn/data/core_login.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _apiError(String message) => throwsA(
  isA<ApiException>()
      .having((error) => error.message, 'message', message)
      .having((error) => error.toString(), 'toString', message),
);

void main() {
  group('coreLoginTokens', () {
    test('returns the token from the core result', () {
      final tokens = coreLoginTokens('{"access_token":"jwt"}');
      expect(tokens.accessToken, 'jwt');
      expect(tokens.refreshToken, isNull);
      expect(tokens.expiresIn, isNull);
    });

    test('returns the refresh token and lifetime of a refresh-mode login', () {
      final tokens = coreLoginTokens(
        '{"access_token":"jwt","refresh_token":"r.1.sig",'
        '"expires_in":900,"refresh_expires_in":5184000}',
      );
      expect(tokens.accessToken, 'jwt');
      expect(tokens.refreshToken, 'r.1.sig');
      expect(tokens.expiresIn, 900);
    });

    test('throws the exact error the core reports', () {
      expect(
        () => coreLoginTokens('{"error":"Invalid login code"}'),
        _apiError('Invalid login code'),
      );
    });

    test('keeps the code an error comes with', () {
      Matcher withCode(String? code) => throwsA(
        isA<ApiException>().having((error) => error.code, 'code', code),
      );
      expect(
        () => coreLoginTokens(
          '{"error":"No way there","code":"SERVER_UNREACHABLE"}',
        ),
        withCode(ApiException.serverUnreachable),
      );
      expect(() => coreLoginTokens('{"error":"No"}'), withCode(null));
      expect(() => coreLoginTokens('{"error":"No","code":5}'), withCode(null));
    });

    test('keeps working with a core that returns a bare token', () {
      final tokens = coreLoginTokens('eyJhbGciOiJIUzI1NiJ9.e30.sig');
      expect(tokens.accessToken, 'eyJhbGciOiJIUzI1NiJ9.e30.sig');
      expect(tokens.refreshToken, isNull);
    });

    test('returns no token when the core gives nothing usable', () {
      expect(coreLoginTokens(null).accessToken, '');
      expect(coreLoginTokens('').accessToken, '');
      expect(coreLoginTokens('{not json').accessToken, '');
      expect(coreLoginTokens('{"error":"  "}').accessToken, '');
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

  group('loginErrorText', () {
    test('says in every language what to do when no server is reached', () {
      const error = ApiException(
        'No way there',
        code: ApiException.serverUnreachable,
      );
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        expect(loginErrorText(error, l10n), l10n.loginServerUnreachable);
      }
      expect(
        lookupAppLocalizations(const Locale('fa')).loginServerUnreachable,
        contains('اول وصل شو'),
      );
    });

    test("shows the server's own words for a refusal", () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(
        loginErrorText(const ApiException('Invalid login code'), l10n),
        'Invalid login code',
      );
      expect(loginErrorText(StateError('x'), l10n), l10n.loginFailed);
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
