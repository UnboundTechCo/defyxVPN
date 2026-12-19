import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_chart.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/history_footer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_entrance.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/top_shares_card.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The days on this device: time protected each day, the methods and the
/// countries it went through, then where it is kept and how to clear it.
class InsightsUsage extends StatelessWidget {
  const InsightsUsage({super.key, required this.summary, this.order = 0});

  final InsightsSummary summary;

  /// Where its parts come in, after the parts above them.
  final int order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsightsEntrance(
          order: order,
          child: Column(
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
        ),
        SizedBox(height: 22.h),
        InsightsEntrance(
          order: order + 1,
          // Protocols left, locations right, in every locale.
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TopSharesCard(
                  title: l10n.insightsTopProtocols,
                  info: l10n.insightsTopProtocolsInfo,
                  shares: summary.protocols,
                ),
              ),
              SizedBox(width: 19.w),
              Expanded(
                child: TopSharesCard(
                  title: l10n.insightsTopLocations,
                  info: l10n.insightsTopLocationsInfo,
                  shares: summary.locations,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        InsightsEntrance(order: order + 2, child: const HistoryFooter()),
      ],
    );
  }
}
