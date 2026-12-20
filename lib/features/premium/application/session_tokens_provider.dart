import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens.dart';
import 'package:defyx_vpn/features/premium/data/api/session_token_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The premium sign-in's tokens, one keeper for the whole app so that a
/// refresh is never sent twice at once.
final sessionTokensProvider = Provider<SessionTokens>(
  (ref) => SessionTokens(
    storage: ref.read(secureStorageProvider),
    api: () async => SessionTokenApi(
      baseUrl: await premiumBaseUrl(ref.read(flowlineServiceProvider)),
    ),
    onSessionEnded: () => ref.read(authProvider.notifier).logout(),
  ),
);
