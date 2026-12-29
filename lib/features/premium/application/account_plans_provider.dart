import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/domain/account_plan.dart';
import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The account's plans, read from its connection methods, so they show offline
/// too. Null while the methods are not loaded yet.
final accountPlansProvider = Provider<List<AccountPlan>?>((ref) {
  final methods = ref.watch(
    settingsProvider.select(
      (settings) => settings.groups[SettingsGroupId.connectionMethod]?.items,
    ),
  );
  if (methods == null || methods.isEmpty) return null;
  return accountPlansOf(methods);
});

/// What is left of a subscription, by its id; asked again each time the
/// account page opens.
final planUsageProvider = FutureProvider.autoDispose
    .family<SubscriptionUsageResponse, int>((ref, subscriptionId) async {
      final api = await ref.read(premiumApiServiceProvider.future);
      return api.getPlanUsage(subscriptionId);
    });
