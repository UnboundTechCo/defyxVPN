import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How often connecting worked this week, and how long it usually took.
class ReliabilityRow extends StatelessWidget {
  const ReliabilityRow({super.key, required this.summary});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typical = summary.typicalConnectTime;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Tile(
            icon: Icons.verified_outlined,
            text: l10n.insightsReliability(summary.successes, summary.attempts),
          ),
        ),
        if (typical != null) ...[
          SizedBox(width: 12.w),
          Expanded(
            child: _Tile(
              icon: Icons.timer_outlined,
              text: l10n.insightsConnectTime(typical.inSeconds),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
    decoration: BoxDecoration(
      color: InsightsStyle.card,
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Row(
      children: [
        Icon(icon, size: 16.w, color: InsightsStyle.barSelected),
        SizedBox(width: 8.w),
        Expanded(child: Text(text, maxLines: 2, style: InsightsStyle.item())),
      ],
    ),
  );
}
