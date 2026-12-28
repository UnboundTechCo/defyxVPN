import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';

/// Records what is bought: the plans' ids and device counts.
class SellingPremiumApi extends PremiumApiService {
  SellingPremiumApi() : super(baseUrl: 'http://localhost');

  final bought = <(int, int?)>[];

  /// What the server answers instead of selling.
  ApiException? refusal;

  @override
  Future<void> subscribeToPlan(
    int planId,
    String timezone, {
    int? devices,
  }) async {
    final refused = refusal;
    if (refused != null) throw refused;
    bought.add((planId, devices));
  }
}

/// Serves [api] where the app asks for the Premium API.
class SellingPremiumApiNotifier extends PremiumApiServiceNotifier {
  SellingPremiumApiNotifier(this.api);

  final PremiumApiService api;

  @override
  Future<PremiumApiService> build() async => api;
}
