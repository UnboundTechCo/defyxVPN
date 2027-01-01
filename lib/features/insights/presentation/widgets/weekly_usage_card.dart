import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/premium_glass.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_panel.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_chart.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the apps used on each of the last seven days. Part of Premium: users
/// known not to have it see it dimly under glass, without its amounts.
class WeeklyUsageCard extends ConsumerWidget {
  const WeeklyUsageCard({
    super.key,
    required this.summary,
    required this.connected,
  });

  final InsightsSummary summary;

  /// Whether the page has its connected (green) background.
  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locked = ref.watch(premiumStatusProvider) == false;
    final chart = WeeklyUsageChart(
      week: summary.week,
      connected: connected,
      amounts: !locked,
    );
    return UsagePanel(
      title: l10n.insightsWeeklyUsage,
      info: l10n.insightsWeeklyUsageInfo(InsightsSummary.weekDays),
      cover: locked ? PremiumGlass(name: l10n.insightsWeeklyUsage) : null,
      child: locked
          ? ExcludeSemantics(
              child: IgnorePointer(child: Opacity(opacity: 0.2, child: chart)),
            )
          : chart,
    );
  }
}
