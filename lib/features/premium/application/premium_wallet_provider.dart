import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/data/purchase/balance_products.dart';
import 'package:defyx_vpn/features/premium/data/purchase/balance_purchase_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final balanceProvider = FutureProvider<double>((ref) async {
  if (!ref.read(authProvider.notifier).isLoggedIn) {
    return 0;
  }
  final premiumService = await ref.watch(premiumApiServiceProvider.future);
  try {
    final response = await premiumService.getBalance();
    return response.balance;
  } catch (_) {
    return 0;
  }
});

final balancePurchaseServiceProvider = Provider<BalancePurchaseService>((ref) {
  final service = BalancePurchaseService(
    premiumApi: () => ref.read(premiumApiServiceProvider.future),
    productIds: balanceProductIds,
    refreshBalance: () async {
      ref.invalidate(balanceProvider);
      await ref.read(balanceProvider.future);
    },
  );
  ref.onDispose(service.dispose);
  return service;
});
