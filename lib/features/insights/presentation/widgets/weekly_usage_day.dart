import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One day of the weekly usage: the bar of what was sent, that of what was
/// received, and the day and month under them. All of it is the tap target.
class WeeklyUsageDay extends StatelessWidget {
  const WeeklyUsageDay({
    super.key,
    required this.height,
    required this.up,
    required this.down,
    required this.upload,
    required this.dimmed,
    required this.day,
    required this.month,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final double height;

  /// From 0 to 1: against the week's tallest bar.
  final double up;
  final double down;

  /// The color of the first bar.
  final Color upload;

  /// The color of the day and month while not [selected].
  final Color dimmed;
  final String day;
  final String month;
  final bool selected;

  /// What a screen reader says for the day.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : dimmed;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _bar(up, upload),
                  SizedBox(width: 1.w),
                  _bar(down, InsightsStyle.download),
                ],
              ),
            ),
            SizedBox(height: 5.h),
            _label(day, color, selected ? FontWeight.w700 : null),
            _label(month, color, null),
          ],
        ),
      ),
    );
  }

  /// A day with anything at all shows at least a round dot.
  Widget _bar(double share, Color color) => Container(
    width: 5.w,
    height: share <= 0 ? 0 : math.max(share * height, 5.w),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(1.5.w),
    ),
  );

  Widget _label(String text, Color color, FontWeight? weight) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      style: InsightsStyle.item(
        color: color,
        size: 8,
      ).copyWith(fontWeight: weight, height: 1.1),
    ),
  );
}
