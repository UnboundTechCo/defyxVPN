import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_chart.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/history_footer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/live_data_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/top_shares_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_card.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The days on this device: time protected each day, the methods and the
/// countries it went through, how much data goes through now, went through
/// each day and in all, then where it is kept and how to clear it.
class InsightsUsage extends StatelessWidget {
  const InsightsUsage({
    super.key,
    required this.summary,
    required this.connected,
  });

  final InsightsSummary summary;

  /// Whether the page has its connected (green) background.
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final barColor = InsightsStyle.shareBar(connected: connected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InsightsLabel(
              l10n.insightsActivityDays(InsightsSummary.dayCount),
              onInfo: () => InsightsExplainer.show(
                context,
                title: l10n.insightsActivityDays(InsightsSummary.dayCount),
                body: l10n.insightsActivityInfo(InsightsSummary.dayCount),
              ),
            ),
            SizedBox(height: 11.h),
            ActivityChart(summary: summary),
          ],
        ),
        SizedBox(height: 22.h),
        // Protocols left, locations right, in every locale.
        Row(
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TopSharesCard(
                title: l10n.insightsTopProtocols,
                info: l10n.insightsTopProtocolsInfo,
                shares: summary.protocols,
                barColor: barColor,
              ),
            ),
            SizedBox(width: 19.w),
            Expanded(
              child: TopSharesCard(
                title: l10n.insightsTopLocations,
                info: l10n.insightsTopLocationsInfo,
                shares: summary.locations,
                barColor: barColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 22.h),
        // Left and right as the cards above.
        Row(
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: LiveDataCard(connected: connected)),
            SizedBox(width: 19.w),
            Expanded(
              child: WeeklyUsageCard(summary: summary, connected: connected),
            ),
          ],
        ),
        if (DataUseCard.shows(summary.data)) ...[
          SizedBox(height: 22.h),
          DataUseCard(data: summary.data),
        ],
        SizedBox(height: 24.h),
        const HistoryFooter(),
      ],
    );
  }
}
