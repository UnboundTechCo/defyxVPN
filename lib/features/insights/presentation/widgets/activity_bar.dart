import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One day of the activity chart: a track, the day's bar [fraction] high,
/// the day of the month under it and, when [selected], its time above.
class ActivityBar extends StatelessWidget {
  const ActivityBar({
    super.key,
    required this.fraction,
    required this.day,
    required this.time,
    required this.selected,
    required this.onTap,
  });

  final double fraction;
  final int day;
  final Duration time;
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
          SizedBox(
            height: 20.h,
            child: selected
                ? OverflowBox(maxWidth: 60.w, child: _Tooltip(time))
                : null,
          ),
          Expanded(
            child: Container(
              width: 10.w,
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

class _Tooltip extends StatelessWidget {
  const _Tooltip(this.time);

  final Duration time;

  @override
  Widget build(BuildContext context) {
    final minutes = (time.inMinutes % 60).toString().padLeft(2, '0');
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        '${time.inHours}:$minutes',
        maxLines: 1,
        style: InsightsStyle.item(
          color: Colors.black,
        ).copyWith(fontSize: 10.sp),
      ),
    );
  }
}
