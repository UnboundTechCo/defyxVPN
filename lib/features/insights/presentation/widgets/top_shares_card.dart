import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A labelled card listing [shares] most first: a bar as long as each
/// one's time against the first, and its name. The bars grow in.
class TopSharesCard extends StatelessWidget {
  const TopSharesCard({super.key, required this.title, required this.shares});

  final String title;
  final List<UsageShare> shares;

  static const double rowPitch = 19;
  static const double _padding = 14;

  /// Tall enough for a full list, so the two cards side by side match.
  static double get minHeight =>
      2 * _padding + rowPitch * InsightsSummary.shareRows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final most = shares.isEmpty ? 0 : shares.first.time.inSeconds;
    final still = InsightsStyle.still(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InsightsLabel(title),
        SizedBox(height: 8.h),
        Container(
          constraints: BoxConstraints(minHeight: minHeight.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: _padding.h),
          decoration: BoxDecoration(
            color: InsightsStyle.card,
            borderRadius: BorderRadius.circular(12.r),
          ),
          alignment: shares.isEmpty ? Alignment.center : null,
          child: shares.isEmpty
              ? Text('—', style: InsightsStyle.item(color: InsightsStyle.label))
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: still ? 1 : 0, end: 1),
                  duration: still ? Duration.zero : const Duration(seconds: 1),
                  curve: InsightsStyle.curve,
                  builder: (context, grow, _) => Column(
                    children: [
                      for (final share in shares)
                        _ShareRow(
                          name: (share.name ?? l10n.insightsOther)
                              .toUpperCase(),
                          fraction: most == 0
                              ? 0
                              : share.time.inSeconds / most * grow,
                          time: InsightsStyle.duration(l10n, share.time),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.name,
    required this.fraction,
    required this.time,
  });

  final String name;
  final double fraction;
  final String time;

  @override
  Widget build(BuildContext context) {
    final height = 11.w;
    return Semantics(
      label: '$name: $time',
      excludeSemantics: true,
      child: SizedBox(
        height: TopSharesCard.rowPitch.h,
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  // Even the least share shows as a sliver.
                  child: Container(
                    width: math.max(
                      4.w,
                      constraints.maxWidth * fraction.clamp(0.0, 1.0),
                    ),
                    height: height,
                    decoration: BoxDecoration(
                      color: InsightsStyle.bar,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            SizedBox(
              width: 56.w,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: InsightsStyle.item(size: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
