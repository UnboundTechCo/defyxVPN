import 'package:defyx_vpn/features/premium/application/session_tokens.dart';
import 'package:defyx_vpn/features/premium/data/api/session_token_api.dart';

import 'fake_secure_storage.dart';
import 'scripted_server.dart';

/// The answer of a refresh or exchange that worked.
const freshPair = {
  'access_token': 'access-2',
  'refresh_token': 'refresh-2',
  'expires_in': 900,
};

/// A [SessionTokens] on fake storage, a local server and a clock the test
/// moves.
class SessionTokensRig {
  final server = ScriptedServer()..answer = (_) => (201, freshPair);
  final storage = FakeSecureStorage();
  DateTime now = DateTime(2026, 12, 20, 12);
  int sessionsEnded = 0;

  Future<void> start() => server.start();

  Future<void> close() => server.close();

  /// A new keeper, as at an app start.
  SessionTokens tokens() => SessionTokens(
    storage: storage,
    api: () async => SessionTokenApi(baseUrl: server.baseUrl),
    onSessionEnded: () async => sessionsEnded++,
    clock: () => now,
  );

  /// Waits, briefly, for work left running in the background.
  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }
}
