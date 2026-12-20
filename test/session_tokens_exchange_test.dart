// An app token from before refresh mode keeps working, and is moved to
// refresh mode once, in the background.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/session_tokens_rig.dart';

void main() {
  late SessionTokensRig rig;

  setUp(() async {
    rig = SessionTokensRig();
    await rig.start();
  });

  tearDown(() => rig.close());

  group('an older sign-in', () {
    setUp(() => rig.storage.values[premiumTokenKey] = 'legacy');

    test('keeps its token while it moves to refresh mode', () async {
      expect(await rig.tokens().accessToken(), 'legacy');

      await rig.until(
        () => rig.storage.values.containsKey(premiumRefreshTokenKey),
      );
      expect(rig.server.paths, ['/auth/token/exchange']);
      expect(rig.server.seen.single.body, {'access_token': 'legacy'});
      expect(rig.storage.values[premiumTokenKey], 'access-2');
      expect(rig.storage.values[premiumRefreshTokenKey], 'refresh-2');
    });

    test('is not offered again once the server refused it', () async {
      rig.server.answer = (_) => (409, const {'message': 'Already exchanged'});
      expect(await rig.tokens().accessToken(), 'legacy');
      await rig.until(
        () => rig.storage.values.containsKey(premiumNoExchangeKey),
      );

      expect(await rig.tokens().accessToken(), 'legacy');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(rig.server.seen, hasLength(1));
      expect(rig.storage.values[premiumTokenKey], 'legacy');
    });

    test('is offered again on the next start after no answer', () async {
      rig.server.answer = (_) => (503, const {});
      final sessions = rig.tokens();
      await sessions.accessToken();
      await rig.until(() => rig.server.seen.isNotEmpty);
      await sessions.accessToken();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(rig.server.seen, hasLength(1), reason: 'once per start');
      expect(rig.storage.values.containsKey(premiumNoExchangeKey), isFalse);

      rig.server.answer = (_) => (201, freshPair);
      await rig.tokens().accessToken();
      await rig.until(
        () => rig.storage.values.containsKey(premiumRefreshTokenKey),
      );
      expect(rig.storage.values[premiumTokenKey], 'access-2');
    });
  });

  test('a token from an older server or core has no refresh token', () async {
    final sessions = rig.tokens();
    await sessions.save(const SignInTokens('long-lived'));

    expect(await sessions.canRefresh(), isFalse);
    expect(rig.storage.values.containsKey(premiumTokenExpiresAtKey), isFalse);
  });
}
