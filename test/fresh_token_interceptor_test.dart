// The premium API signs each request with the access token in hand, and gets
// a new one once when the server refuses it.

import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/domain/access_token_source.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/scripted_server.dart';

class _Tokens implements AccessTokenSource {
  String current = 'access-1';
  String? next = 'access-2';
  int refreshes = 0;

  @override
  Future<String> accessToken() async => current;

  @override
  Future<String?> refreshNow() async {
    refreshes++;
    final fresh = next;
    if (fresh != null) current = fresh;
    return fresh;
  }
}

void main() {
  late ScriptedServer server;
  late _Tokens tokens;
  late PremiumApiService api;

  setUp(() async {
    server = ScriptedServer();
    await server.start();
    tokens = _Tokens();
    api = PremiumApiService(baseUrl: server.baseUrl, tokens: tokens);
  });

  tearDown(() => server.close());

  test('signs each request with the token in hand', () async {
    server.answer = (_) => (201, const {});
    await api.deleteAccount();
    tokens.current = 'access-9';
    await api.deleteAccount();

    expect(server.seen.map((request) => request.auth), [
      'Bearer access-1',
      'Bearer access-9',
    ]);
  });

  test('retries a refused request once with a new token', () async {
    server.answer = (request) => request.auth == 'Bearer access-2'
        ? (201, const {})
        : (401, const {'message': 'Unauthorized'});

    await api.deleteAccount();

    expect(tokens.refreshes, 1);
    expect(server.seen.map((request) => request.auth), [
      'Bearer access-1',
      'Bearer access-2',
    ]);
  });

  test('reports the refusal when no new token can be had', () async {
    tokens.next = null;
    server.answer = (_) => (401, const {'message': 'Unauthorized'});

    await expectLater(api.deleteAccount(), throwsA(isA<ApiException>()));
    expect(server.seen, hasLength(1));
  });

  test('does not retry twice', () async {
    server.answer = (_) => (401, const {'message': 'Unauthorized'});

    await expectLater(api.deleteAccount(), throwsA(isA<ApiException>()));
    expect(tokens.refreshes, 1);
    expect(server.seen, hasLength(2));
  });

  test('signs in without a token, asking for refresh tokens', () async {
    server.answer = (_) => (
      201,
      const {'access_token': 'a', 'refresh_token': 'r', 'expires_in': 900},
    );

    final login = await api.guestModeLoginAndroid('device-1');

    expect(login.tokens.refreshToken, 'r');
    expect(server.seen.single.auth, isNull);
    expect(server.seen.single.body['token_mode'], 'refresh');
    expect(tokens.refreshes, 0);
  });
}
