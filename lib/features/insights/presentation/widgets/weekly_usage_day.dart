import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_bars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One day of the weekly usage: its bars, and the day and month under them.
/// All of it is the tap target.
class WeeklyUsageDay extends StatelessWidget {
  const WeeklyUsageDay({
    super.key,
    required this.up,
    required this.down,
    required this.day,
    required this.month,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  /// From 0 to 1: against the week's tallest bar.
  final double up;
  final double down;
  final String day;
  final String month;
  final bool selected;

  /// What a screen reader says for the day.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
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
          UsageBars(
            up: up,
            down: down,
            upColor: InsightsStyle.upload,
            downColor: InsightsStyle.download,
          ),
          SizedBox(height: 5.h),
          _label(day, 8),
          _label(month, 6),
        ],
      ),
    ),
  );

  Widget _label(String text, double size) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      style: InsightsStyle.item(
        color: InsightsStyle.dayLabel,
        size: size,
      ).copyWith(height: 1.1),
    ),
  );
}
