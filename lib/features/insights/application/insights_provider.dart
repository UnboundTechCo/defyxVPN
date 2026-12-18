import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final usageHistoryStoreProvider = Provider<UsageHistoryStore>(
  (ref) => UsageHistoryStore(),
);

/// The last two weeks of connections, for the Insights screen.
final insightsSummaryProvider = FutureProvider.autoDispose<InsightsSummary>((
  ref,
) async {
  final sessions = await ref.watch(usageHistoryStoreProvider).load();
  return InsightsSummary.from(sessions, DateTime.now());
});
