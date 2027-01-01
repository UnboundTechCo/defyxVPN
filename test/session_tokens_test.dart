// The premium sign-in's tokens: refreshed before they run out, and nobody
// signed out by a bad network.

import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/session_tokens_rig.dart';

String _jwtExpiringAt(DateTime at) {
  final claims = {'sub': 7, 'exp': at.millisecondsSinceEpoch ~/ 1000};
  final payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
  return 'e30.${payload.replaceAll('=', '')}.sig';
}

void main() {
  late SessionTokensRig rig;

  SessionTokens tokens() => rig.tokens();

  Future<void> signIn(SessionTokens sessions) => sessions.save(
    const SignInTokens('access-1', refreshToken: 'refresh-1', expiresIn: 900),
  );

  setUp(() async {
    rig = SessionTokensRig();
    await rig.start();
  });

  tearDown(() => rig.close());

  group('a refresh-mode sign-in', () {
    test('uses its access token while it lasts', () async {
      final sessions = tokens();
      await signIn(sessions);
      rig.now = rig.now.add(const Duration(minutes: 13));

      expect(await sessions.accessToken(), 'access-1');
      expect(rig.server.seen, isEmpty);
    });

    test('is refreshed a minute before it runs out, once at a time', () async {
      final sessions = tokens();
      await signIn(sessions);
      rig.now = rig.now.add(const Duration(minutes: 14));

      final answers = await Future.wait([
        sessions.accessToken(),
        sessions.accessToken(),
      ]);

      expect(answers, ['access-2', 'access-2']);
      expect(rig.server.paths, ['/auth/token/refresh']);
      expect(rig.server.seen.single.body, {'refresh_token': 'refresh-1'});
      expect(rig.storage.values[premiumTokenKey], 'access-2');
      expect(rig.storage.values[premiumRefreshTokenKey], 'refresh-2');
      expect(
        rig.storage.values[premiumTokenExpiresAtKey],
        rig.now.add(const Duration(seconds: 900)).toIso8601String(),
      );
    });

    test('keeps its token when the server cannot be reached', () async {
      final sessions = tokens();
      await signIn(sessions);
      rig.now = rig.now.add(const Duration(minutes: 15));
      rig.server.answer = (_) => (502, const {});

      expect(await sessions.accessToken(), 'access-1');
      expect(await sessions.accessToken(), 'access-1');
      expect(
        rig.server.seen,
        hasLength(1),
        reason: 'waits before trying again',
      );
      expect(rig.sessionsEnded, 0);

      rig.now = rig.now.add(SessionTokens.retryPause);
      rig.server.answer = (_) => (201, freshPair);
      expect(await sessions.accessToken(), 'access-2');
    });

    test('tries again as soon as the VPN is up', () async {
      final sessions = tokens();
      await signIn(sessions);
      expect(sessions.resume(), isFalse, reason: 'nothing failed yet');
      rig.now = rig.now.add(const Duration(minutes: 15));
      rig.server.answer = (_) => (502, const {});
      expect(await sessions.accessToken(), 'access-1');

      rig.server.answer = (_) => (201, freshPair);
      expect(sessions.resume(), isTrue);
      expect(await sessions.accessToken(), 'access-2');
      expect(sessions.resume(), isFalse);
    });

    test('signs out once the server says its session has ended', () async {
      final sessions = tokens();
      await signIn(sessions);
      rig.now = rig.now.add(const Duration(minutes: 15));
      rig.server.answer = (_) => (401, const {'message': 'Unauthorized'});

      expect(await sessions.accessToken(), '');
      expect(rig.sessionsEnded, 1);
      expect(rig.storage.values.containsKey(premiumRefreshTokenKey), isFalse);
    });

    test('is refreshed after the server refused its token', () async {
      final sessions = tokens();
      await signIn(sessions);

      expect(await sessions.refreshNow(), 'access-2');
      expect(rig.server.paths, ['/auth/token/refresh']);
    });

    test('drops a refresh that came back after signing out', () async {
      final sessions = tokens();
      await signIn(sessions);
      rig.server.answer = (request) {
        if (request.path == '/auth/token/refresh') {
          rig.storage.values.remove(premiumRefreshTokenKey);
          rig.storage.values.remove(premiumTokenKey);
        }
        return (201, freshPair);
      };

      expect(await sessions.refreshNow(), isNull);
      expect(rig.storage.values.containsKey(premiumTokenKey), isFalse);
      await rig.until(() => rig.server.seen.length == 2);
      expect(rig.server.paths.last, '/auth/token/revoke');
      expect(rig.server.seen.last.body, {'refresh_token': 'refresh-2'});
    });

    test('goes by the token\'s own expiry without a saved one', () async {
      final sessions = tokens();
      rig.storage.values[premiumTokenKey] = _jwtExpiringAt(
        rig.now.add(const Duration(seconds: 30)),
      );
      rig.storage.values[premiumRefreshTokenKey] = 'refresh-1';

      expect(await sessions.accessToken(), 'access-2');
    });

    test('is signed out on the server when forgotten', () async {
      final sessions = tokens();
      await signIn(sessions);

      await sessions.forget();

      expect(rig.storage.values, isEmpty);
      await rig.until(() => rig.server.seen.isNotEmpty);
      expect(rig.server.paths, ['/auth/token/revoke']);
      expect(rig.server.seen.single.body, {'refresh_token': 'refresh-1'});
    });
  });
}
