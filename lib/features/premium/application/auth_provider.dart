import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/premium_wallet_provider.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/premium/data/token_claims.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthData {
  final String email;
  final bool isLoggedIn;

  /// Signed in to an Apple guest account, which has no email to show.
  final bool isGuest;

  AuthData({
    required this.email,
    required this.isLoggedIn,
    this.isGuest = false,
  });
}

/// The backend gives Apple guest accounts a placeholder address made from the
/// device id (`<id>@guest.apple.com`). It means nothing to the user.
const _guestEmailSuffix = '@guest.apple.com';

/// The signed-in state for [token]. Only email/password login hands us the
/// address ([storedEmail]), so the email comes from the token's `email` claim,
/// which the backend sets for every customer login except guest mode. That
/// covers code login and Apple, which sends the email on the first login only.
@visibleForTesting
AuthData signedInAuthData(String token, {String storedEmail = ''}) {
  final claims = tokenClaims(token);
  final claimEmail = claims?['email'];
  final email = claimEmail is String && claimEmail.isNotEmpty
      ? claimEmail
      : storedEmail;

  if (email.toLowerCase().endsWith(_guestEmailSuffix)) {
    return AuthData(email: '', isLoggedIn: true, isGuest: true);
  }

  return AuthData(
    email: email,
    isLoggedIn: true,
    isGuest: email.isEmpty && claims != null,
  );
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthData>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthData> {
  @override
  Future<AuthData> build() async {
    final storage = ref.read(secureStorageProvider);

    final token = await storage.read(premiumTokenKey) ?? '';
    if (token.isEmpty) return AuthData(email: '', isLoggedIn: false);

    final email = await storage.read(premiumEmailKey) ?? '';

    return signedInAuthData(token, storedEmail: email);
  }

  Future<void> login(String email, SignInTokens tokens) async {
    final storage = ref.read(secureStorageProvider);

    await ref.read(sessionTokensProvider).save(tokens);
    await storage.write(premiumEmailKey, email);

    state = AsyncData(signedInAuthData(tokens.accessToken, storedEmail: email));
    clear();
  }

  Future<void> loginByCode(SignInTokens tokens) async {
    await ref.read(sessionTokensProvider).save(tokens);

    state = AsyncData(signedInAuthData(tokens.accessToken));
    clear();
  }

  /// The core says the server refused the token. A sign-in with a refresh
  /// token gets a new one, and signs out only once its session has ended; an
  /// older sign-in signs out.
  Future<void> tokenRejected() async {
    final sessions = ref.read(sessionTokensProvider);
    if (await sessions.canRefresh()) {
      await sessions.refreshNow();
      return;
    }
    await logout();
  }

  Future<void> logout() async {
    final storage = ref.read(secureStorageProvider);

    await ref.read(sessionTokensProvider).forget();
    await storage.delete(premiumEmailKey);
    clear();
    state = AsyncData(AuthData(email: '', isLoggedIn: false));

    // The account's methods go now, not only once a new flowline arrives:
    // signing out offline would otherwise keep them listed and connectable.
    await ref.read(flowlineServiceProvider).dropAccountMethods();
  }

  /// The access token to send now, refreshed first when it is about to run
  /// out. Empty when signed out.
  Future<String> getToken() => ref.read(sessionTokensProvider).accessToken();

  void clear() {
    ref.invalidate(premiumApiServiceProvider);
    ref.invalidate(balanceProvider);
  }

  get isLoggedIn => state.value?.isLoggedIn ?? false;
}
