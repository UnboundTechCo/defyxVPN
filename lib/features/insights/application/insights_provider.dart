import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/home_region.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

final usageHistoryStoreProvider = Provider<UsageHistoryStore>(
  (ref) => UsageHistoryStore(),
);

/// Where the data that went through is asked for; replaced in tests.
final dataUsePortProvider = Provider<DataUsePort>((ref) => VpnPorts.dataUse);

/// Whether this device keeps an Insights history. Not on TV, which is often
/// shared, nor while Insights is hidden.
final insightsHistoryEnabledProvider = Provider<bool>(
  (ref) => AppFeatures.insights && !TvSupport.isTv,
);

/// The last two weeks, for the Insights screen.
final insightsSummaryProvider = FutureProvider.autoDispose<InsightsSummary>((
  ref,
) async {
  final history = await ref.watch(usageHistoryStoreProvider).load();
  return InsightsSummary.from(history, DateTime.now());
});

/// The device's own country, from its time zone; null when unknown.
final homeCountryProvider = FutureProvider<String?>((ref) async {
  try {
    final zone = await FlutterTimezone.getLocalTimezone();
    return HomeRegion.ofTimeZone(zone.identifier);
  } catch (_) {
    return null;
  }
});

/// Deletes the whole Insights history. Takes the container, not a widget's
/// ref, as it may run after the screen that asked has gone.
Future<void> clearInsightsHistory(ProviderContainer container) async {
  await container.read(usageHistoryStoreProvider).clear();
  container.invalidate(insightsSummaryProvider);
}
