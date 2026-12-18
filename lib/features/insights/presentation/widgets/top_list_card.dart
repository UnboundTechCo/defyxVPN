import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A labelled card of [entries]: a bar for each one's share, then its name.
/// The [InsightsSummary.other] entry is shown as [otherName].
class TopListCard extends StatelessWidget {
  const TopListCard({
    super.key,
    required this.title,
    required this.entries,
    required this.otherName,
  });

  final String title;
  final List<ShareEntry> entries;
  final String otherName;

  @override
  Widget build(BuildContext context) {
    final most = entries.fold<double>(0, (m, e) => e.share > m ? e.share : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InsightsLabel(title),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: InsightsStyle.card,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            children: [
              for (final entry in entries)
                _ShareRow(
                  name: entry.name == InsightsSummary.other
                      ? otherName
                      : entry.name,
                  fraction: most == 0 ? 0 : entry.share / most,
                ),
              if (entries.isEmpty) _ShareRow(name: '—', fraction: 0),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.name, required this.fraction});

  final String name;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0.04, 1.0),
                child: Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: InsightsStyle.bar,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 72.w),
            child: Text(
              name.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: InsightsStyle.item().copyWith(fontSize: 11.sp),
            ),
          ),
        ],
      ),
    );
  }
}
