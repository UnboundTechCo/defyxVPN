import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/top_shares_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A label that explains the part and, under it, a card as tall as the top
/// lists' for a small chart.
class UsagePanel extends StatelessWidget {
  const UsagePanel({
    super.key,
    required this.title,
    required this.info,
    required this.child,
    this.cover,
  });

  final String title;
  final String info;
  final Widget child;

  /// Lies over the whole card.
  final Widget? cover;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      InsightsLabel(
        title,
        onInfo: () => InsightsExplainer.show(context, title: title, body: info),
      ),
      SizedBox(height: 8.h),
      Stack(
        children: [
          Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: TopSharesCard.minHeight.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: InsightsStyle.card,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: child,
          ),
          if (cover case final cover?) Positioned.fill(child: cover),
        ],
      ),
    ],
  );
}
