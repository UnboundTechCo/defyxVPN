import 'package:defyx_vpn/core/utils/format_number.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How much data went through Defyx: the apps' part, and under it what Defyx
/// needed for itself, once anything is known of that.
class DataUseCard extends StatelessWidget {
  const DataUseCard({super.key, required this.data});

  final UsedData data;

  /// The least that shows: 0.1 MB.
  static const int _least = 100000;

  /// Whether enough went through to show the card at all.
  static bool shows(UsedData data) => data.apps >= _least || data.own >= _least;

  /// [bytes] as "860 MB" or "2.4 GB", with a decimal only under ten.
  static String amount(AppLocalizations l10n, int bytes) {
    final megabytes = bytes / 1e6;
    // What would round to 1,000 MB is 1 GB.
    final gigabytes = megabytes >= 999.5;
    final value = gigabytes ? megabytes / 1000 : megabytes;
    return '${numFormatNumber(value < 9.95 ? value : value.round())} '
        '${gigabytes ? l10n.marketplaceInfoGigabytes : l10n.marketplaceInfoMegabytes}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsightsLabel(
          l10n.insightsDataUse,
          onInfo: () => InsightsExplainer.show(
            context,
            title: l10n.insightsDataUse,
            body: l10n.insightsDataUseInfo(InsightsSummary.dayCount),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: InsightsStyle.card,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            children: [
              _DataRow(l10n.insightsDataUseApps, amount(l10n, data.apps)),
              if (data.own >= _least) ...[
                SizedBox(height: 10.h),
                _DataRow(
                  l10n.insightsDataUseOwn,
                  l10n.insightsDataUseAtLeast(amount(l10n, data.own)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Whose data it is, and how much.
class _DataRow extends StatelessWidget {
  const _DataRow(this.name, this.amount);

  final String name;
  final String amount;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(name, style: InsightsStyle.item())),
        SizedBox(width: 12.w),
        Text(amount, style: InsightsStyle.item()),
      ],
    ),
  );
}
