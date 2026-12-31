import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One day of the activity chart: a faint track, the day's bar [fraction]
/// of [height] tall, and the day and month under it, all brighter when
/// [selected]. Its whole [width] is the tap target.
class ActivityBar extends StatelessWidget {
  const ActivityBar({
    super.key,
    required this.fraction,
    required this.height,
    required this.width,
    required this.day,
    required this.month,
    required this.selected,
    required this.label,
    required this.onTap,
    this.still = false,
  });

  /// From 0 to 1: the day's time against the chart's longest day.
  final double fraction;

  /// The bar's height for [fraction] in [height]: a day with any time
  /// shows at least a round dot.
  static double heightOf(double fraction, double height) =>
      fraction <= 0 ? 0.0 : math.max(fraction * height, barWidth.w);

  final double height;
  final double width;
  final String day;
  final String month;
  final bool selected;

  /// What a screen reader says for the day.
  final String label;
  final VoidCallback onTap;
  final bool still;

  static const double barWidth = 12;

  @override
  Widget build(BuildContext context) {
    final bar = barWidth.w;
    final tall = heightOf(fraction, height);
    final color = selected ? InsightsStyle.barSelected : InsightsStyle.bar;
    final labelColor = selected ? Colors.white : InsightsStyle.dayLabel;
    final radius = BorderRadius.circular(bar / 2);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            children: [
              Container(
                width: bar,
                height: height,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  color: InsightsStyle.barTrack,
                  borderRadius: radius,
                ),
                // Only the color eases here; the chart grows the height.
                child: SizedBox(
                  width: bar,
                  height: tall,
                  child: AnimatedContainer(
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    curve: InsightsStyle.curve,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: radius,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              _label(day, labelColor, selected ? FontWeight.w700 : null),
              _label(month, labelColor, null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text, Color color, FontWeight? weight) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      style: InsightsStyle.item(
        color: color,
        size: 9,
      ).copyWith(fontWeight: weight, height: 1.1),
    ),
  );
}
