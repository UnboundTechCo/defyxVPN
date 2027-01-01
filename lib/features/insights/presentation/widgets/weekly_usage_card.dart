import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/premium_lock.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_panel.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_chart.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_locked.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the apps used on each of the last seven days. Part of Premium: users
/// known not to have it see a lock instead.
class WeeklyUsageCard extends ConsumerWidget {
  const WeeklyUsageCard({super.key, required this.summary});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locked = ref.watch(premiumStatusProvider) == false;
    return UsagePanel(
      title: l10n.insightsWeeklyUsage,
      info: l10n.insightsWeeklyUsageInfo(InsightsSummary.weekDays),
      cover: locked ? PremiumLock(name: l10n.insightsWeeklyUsage) : null,
      child: locked
          ? const WeeklyUsageLocked()
          : WeeklyUsageChart(week: summary.week),
    );
  }
}
