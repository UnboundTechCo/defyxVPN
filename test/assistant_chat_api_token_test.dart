// The assistant chat signs in with the premium session's access token, kept
// fresh, so a signed-in customer (Premium or the device's guest) gets the
// chat and not "Preparing…" for ever.

import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/session_dio.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/scripted_server.dart';

class _Tokens implements SessionTokens {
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

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Service extends PremiumApiServiceNotifier {
  @override
  Future<PremiumApiService> build() async =>
      PremiumApiService(baseUrl: 'http://127.0.0.1:1/');
}

ProviderContainer _container(_Tokens tokens) => ProviderContainer(
  overrides: [
    sessionTokensProvider.overrideWithValue(tokens),
    premiumApiServiceProvider.overrideWith(_Service.new),
    chatDeviceProvider.overrideWith((_) async => ChatDevice()),
  ],
);

void main() {
  group('HttpAssistantChatApi', () {
    late ScriptedServer server;
    late _Tokens tokens;
    late HttpAssistantChatApi api;

    setUp(() async {
      server = ScriptedServer();
      await server.start();
      tokens = _Tokens();
      api = HttpAssistantChatApi(
        sessionDio(HttpAssistantChatApi.options(server.baseUrl), tokens),
      );
    });

    tearDown(() => server.close());

    test('signs each request with the token in hand', () async {
      server.answer = (_) => (200, const {'enabled': true});
      await api.load();
      tokens.current = 'access-9';
      final chat = await api.load();

      expect(chat.enabled, isTrue);
      expect(server.seen.map((request) => request.auth), [
        'Bearer access-1',
        'Bearer access-9',
      ]);
    });

    test('retries a refused request once with a new token', () async {
      server.answer = (request) => request.auth == 'Bearer access-2'
          ? (200, const {'enabled': true})
          : (401, const {'message': 'Unauthorized'});

      final chat = await api.load();

      expect(chat.enabled, isTrue);
      expect(tokens.refreshes, 1);
    });
  });

  group('assistantChatApiProvider', () {
    test('gives the chat to a signed-in customer', () async {
      final container = _container(_Tokens());
      addTearDown(container.dispose);

      final api = await container.read(assistantChatApiProvider.future);

      expect(api, isA<HttpAssistantChatApi>());
    });

    test('gives none while nobody is signed in', () async {
      final container = _container(_Tokens()..current = '');
      addTearDown(container.dispose);

      expect(await container.read(assistantChatApiProvider.future), isNull);
    });
  });
}
