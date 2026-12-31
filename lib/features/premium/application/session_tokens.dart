import 'dart:async';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/premium/data/api/session_token_api.dart';
import 'package:defyx_vpn/features/premium/data/token_claims.dart';
import 'package:defyx_vpn/features/premium/domain/access_token_source.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';

/// Keeps the premium sign-in's access token fresh.
///
/// A sign-in in refresh mode keeps a short access token and a refresh token,
/// and the access token is swapped for a new one shortly before it runs out.
/// A sign-in from before keeps its long-lived token, which is swapped once, in
/// the background, for a refresh-mode session, so nobody signs in again.
///
/// Made for bad networks: a refresh that cannot reach the server leaves the
/// token in hand as it is and waits [retryPause] before trying again. Only the
/// server saying that the session has ended signs the user out.
class SessionTokens implements AccessTokenSource {
  SessionTokens({
    required ISecureStorage storage,
    required Future<SessionTokenApi> Function() api,
    required Future<void> Function() onSessionEnded,
    DateTime Function()? clock,
  }) : _storage = storage,
       _api = api,
       _onSessionEnded = onSessionEnded,
       _clock = clock ?? DateTime.now;

  /// The access token is refreshed this long before it runs out.
  static const refreshMargin = Duration(minutes: 1);

  /// After a refresh could not reach the server, the next one waits this long.
  static const retryPause = Duration(minutes: 1);

  final ISecureStorage _storage;
  final Future<SessionTokenApi> Function() _api;
  final Future<void> Function() _onSessionEnded;
  final DateTime Function() _clock;

  Future<String>? _refreshing;
  DateTime? _pausedUntil;
  bool _exchangeTried = false;

  /// The access token to send now, refreshed first when it runs out within
  /// [refreshMargin]. Empty when signed out.
  @override
  Future<String> accessToken() async {
    final token = await _read(premiumTokenKey);
    if (token.isEmpty) return token;
    final refreshToken = await _read(premiumRefreshTokenKey);
    if (refreshToken.isEmpty) {
      unawaited(_exchangeOnce(token));
      return token;
    }
    if (_paused || !await _runsOutSoon(token)) return token;
    return _refresh(refreshToken, token);
  }

  /// Whether the sign-in has a refresh token, so a refused access token can
  /// be replaced instead of signing out.
  Future<bool> canRefresh() async =>
      (await _read(premiumRefreshTokenKey)).isNotEmpty;

  /// A new access token after the server refused the one in hand; null when
  /// none can be had (no refresh token, or no answer from the server).
  @override
  Future<String?> refreshNow() async {
    final refreshToken = await _read(premiumRefreshTokenKey);
    if (refreshToken.isEmpty) return null;
    final token = await _read(premiumTokenKey);
    final fresh = await _refresh(refreshToken, token);
    return fresh.isEmpty || fresh == token ? null : fresh;
  }

  /// Lifts the pause after a refresh that could not reach the server: the VPN
  /// may reach it now. True if there was one, so what was asked for meanwhile
  /// went out with a token that had run out.
  bool resume() {
    final missed = _pausedUntil != null;
    _pausedUntil = null;
    return missed;
  }

  /// Keeps the tokens of a sign-in or a refresh.
  Future<void> save(SignInTokens tokens) async {
    await _storage.write(premiumTokenKey, tokens.accessToken);
    await _writeOrDelete(premiumRefreshTokenKey, tokens.refreshToken);
    final expiresIn = tokens.expiresIn;
    await _writeOrDelete(
      premiumTokenExpiresAtKey,
      expiresIn == null
          ? null
          : _clock().add(Duration(seconds: expiresIn)).toIso8601String(),
    );
    await _storage.delete(premiumNoExchangeKey);
    _pausedUntil = null;
    _exchangeTried = false;
  }

  /// Forgets the tokens, and signs the session out on the server without
  /// waiting for it.
  Future<void> forget() async {
    final refreshToken = await _read(premiumRefreshTokenKey);
    for (final key in const [
      premiumTokenKey,
      premiumRefreshTokenKey,
      premiumTokenExpiresAtKey,
      premiumNoExchangeKey,
    ]) {
      await _storage.delete(key);
    }
    if (refreshToken.isNotEmpty) unawaited(_revoke(refreshToken));
  }

  bool get _paused {
    final until = _pausedUntil;
    return until != null && _clock().isBefore(until);
  }

  /// When it runs out, by this device's clock when the server said how long it
  /// lasts (a wrong clock then does no harm), else by the token's own expiry.
  Future<bool> _runsOutSoon(String token) async {
    final expiresAt =
        DateTime.tryParse(await _read(premiumTokenExpiresAtKey)) ??
        _expiryClaim(token);
    return expiresAt != null &&
        !_clock().add(refreshMargin).isBefore(expiresAt);
  }

  DateTime? _expiryClaim(String token) {
    final exp = tokenClaims(token)?['exp'];
    return exp is int ? DateTime.fromMillisecondsSinceEpoch(exp * 1000) : null;
  }

  /// One refresh at a time: callers meanwhile wait for the same answer.
  Future<String> _refresh(String refreshToken, String current) =>
      _refreshing ??= _refreshOnce(
        refreshToken,
        current,
      ).whenComplete(() => _refreshing = null);

  Future<String> _refreshOnce(String refreshToken, String current) async {
    try {
      final tokens = await (await _api()).refresh(refreshToken);
      // Signed out, or in again, while the refresh was on its way.
      if (await _read(premiumRefreshTokenKey) != refreshToken) {
        unawaited(_revoke(tokens.refreshToken!));
        return await _read(premiumTokenKey);
      }
      await save(tokens);
      return tokens.accessToken;
    } catch (error) {
      if (statusOf(error) == 401) {
        // Nothing to sign out on the server: the session has ended there.
        await _storage.delete(premiumRefreshTokenKey);
        await _onSessionEnded();
        return '';
      }
      _pausedUntil = _clock().add(retryPause);
      return current;
    }
  }

  Future<void> _exchangeOnce(String token) async {
    if (_exchangeTried) return;
    _exchangeTried = true;
    try {
      if ((await _read(premiumNoExchangeKey)).isNotEmpty) return;
      final tokens = await (await _api()).exchange(token);
      if (await _read(premiumTokenKey) != token) return;
      await save(tokens);
    } catch (error) {
      // Refused for good: not an app sign-in, or exchanged already. Without
      // an answer, it is tried again the next time the app starts.
      final status = statusOf(error);
      if (status == 400 || status == 403 || status == 409) {
        await _storage.write(premiumNoExchangeKey, '1');
      }
    }
  }

  Future<void> _revoke(String refreshToken) async {
    try {
      await (await _api()).revoke(refreshToken);
    } catch (_) {
      // The session ends by itself when its refresh token goes unused.
    }
  }

  Future<void> _writeOrDelete(String key, String? value) =>
      value == null ? _storage.delete(key) : _storage.write(key, value);

  Future<String> _read(String key) async => await _storage.read(key) ?? '';
}
