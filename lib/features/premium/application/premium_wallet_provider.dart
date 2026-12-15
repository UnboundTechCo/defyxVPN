import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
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
