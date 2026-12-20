import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The premium backend client, signed in with the saved tokens. Its base URL
/// is [premiumBaseUrl].
final premiumApiServiceProvider =
    AsyncNotifierProvider<PremiumApiServiceNotifier, PremiumApiService>(
      PremiumApiServiceNotifier.new,
    );

/// Builds the [PremiumApiService] from the saved settings and tokens.
class PremiumApiServiceNotifier extends AsyncNotifier<PremiumApiService> {
  @override
  Future<PremiumApiService> build() async {
    final baseUrl = await premiumBaseUrl(ref.read(flowlineServiceProvider));
    return PremiumApiService(
      baseUrl: baseUrl,
      tokens: ref.read(sessionTokensProvider),
    );
  }
}

/// The premium backend's base URL: the flowline's first one when saved, else
/// API_BASE_URL from .env.
Future<String> premiumBaseUrl(IFlowlineService flowline) async {
  final settings = await flowline.getSavedFlowlineSettings();
  if (settings != null && settings.baseUrls.isNotEmpty) {
    return settings.baseUrls.first;
  }
  return dotenv.env['API_BASE_URL'] ?? '';
}
