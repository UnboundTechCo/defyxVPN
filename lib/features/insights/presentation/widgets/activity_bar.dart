import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One day of the activity chart: a track, the day's bar [fraction] high,
/// the day of the month under it, brighter when [selected].
class ActivityBar extends StatelessWidget {
  const ActivityBar({
    super.key,
    required this.fraction,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final double fraction;
  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(6.r);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(height: 8.h),
          Expanded(
            child: Container(
              width: 14.w,
              decoration: BoxDecoration(
                color: InsightsStyle.barTrack,
                borderRadius: radius,
              ),
              alignment: Alignment.bottomCenter,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 300),
                heightFactor: fraction.clamp(0.0, 1.0),
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected
                        ? InsightsStyle.barSelected
                        : InsightsStyle.bar,
                    borderRadius: radius,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Text('$day', style: InsightsStyle.label().copyWith(fontSize: 9.sp)),
        ],
      ),
    );
  }
}
