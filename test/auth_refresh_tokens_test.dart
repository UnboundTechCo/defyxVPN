// Signing in keeps the refresh token, and a token the core says the server
// refused is replaced rather than signing the user out.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/session_token_api.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/scripted_server.dart';

void main() {
  late ScriptedServer server;
  late FakeSecureStorage storage;
  late ProviderContainer container;

  setUp(() async {
    server = ScriptedServer()
      ..answer = (_) => (
        201,
        const {
          'access_token': 'access-2',
          'refresh_token': 'refresh-2',
          'expires_in': 900,
        },
      );
    await server.start();
    storage = FakeSecureStorage();
    container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        sessionTokensProvider.overrideWith(
          (ref) => SessionTokens(
            storage: storage,
            api: () async => SessionTokenApi(baseUrl: server.baseUrl),
            onSessionEnded: () async {},
          ),
        ),
      ],
    );
    await container.read(authProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await server.close();
  });

  test('a sign-in keeps its refresh token', () async {
    await container
        .read(authProvider.notifier)
        .loginByCode(const SignInTokens('access-1', refreshToken: 'refresh-1'));

    expect(storage.values[premiumTokenKey], 'access-1');
    expect(storage.values[premiumRefreshTokenKey], 'refresh-1');
    expect(container.read(authProvider).value?.isLoggedIn, isTrue);
  });

  test('a refused token is refreshed, and the user stays in', () async {
    final auth = container.read(authProvider.notifier);
    await auth.loginByCode(
      const SignInTokens('access-1', refreshToken: 'refresh-1'),
    );

    await auth.tokenRejected();

    expect(server.paths, ['/auth/token/refresh']);
    expect(await auth.getToken(), 'access-2');
    expect(container.read(authProvider).value?.isLoggedIn, isTrue);
  });
}
