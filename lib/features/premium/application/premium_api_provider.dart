import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The premium backend client, signed in with the saved token. Its base URL
/// is the flowline's first one when saved, else API_BASE_URL from .env.
final premiumApiServiceProvider =
    AsyncNotifierProvider<PremiumApiServiceNotifier, PremiumApiService>(
      PremiumApiServiceNotifier.new,
    );

/// Builds the [PremiumApiService] from the saved settings and token.
class PremiumApiServiceNotifier extends AsyncNotifier<PremiumApiService> {
  @override
  Future<PremiumApiService> build() async {
    final storage = ref.read(secureStorageProvider);
    String baseUrl = "";
    final flowlineSettings = await ref
        .read(flowlineServiceProvider)
        .getSavedFlowlineSettings();
    if (flowlineSettings != null && flowlineSettings.baseUrls.isNotEmpty) {
      baseUrl = flowlineSettings.baseUrls.first;
    } else {
      baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    }

    final token = await storage.read(premiumTokenKey);

    return PremiumApiService(baseUrl: baseUrl, token: token);
  }
}
