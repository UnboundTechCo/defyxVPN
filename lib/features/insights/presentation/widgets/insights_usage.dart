import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_chart.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/history_footer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/reliability_row.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/speed_history_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/what_works_card.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The week on this device: protected time, how connecting went, the
/// methods that worked and recent speed tests. Before anything is recorded,
/// a note in place of the chart.
class InsightsUsage extends StatelessWidget {
  const InsightsUsage({super.key, required this.summary});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: 20.h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary.hasActivity)
          ActivityChart(summary: summary)
        else
          Text(
            AppLocalizations.of(context).insightsNoActivity,
            textAlign: TextAlign.center,
            style: InsightsStyle.item(color: Colors.white70),
          ),
        if (summary.attempts > 0) ...[gap, ReliabilityRow(summary: summary)],
        if (summary.methods.isNotEmpty) ...[
          gap,
          WhatWorksCard(methods: summary.methods),
        ],
        gap,
        SpeedHistoryCard(speeds: summary.speeds),
        gap,
        const HistoryFooter(),
      ],
    );
  }
}
