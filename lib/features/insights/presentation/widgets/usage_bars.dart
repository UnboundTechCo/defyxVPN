import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The two bars of one day, side by side: what was sent and what was
/// received.
class UsageBars extends StatelessWidget {
  const UsageBars({
    super.key,
    required this.up,
    required this.down,
    required this.upColor,
    required this.downColor,
  });

  /// From 0 to 1: against the chart's tallest bar.
  final double up;
  final double down;
  final Color upColor;
  final Color downColor;

  static double get _barWidth => 5.5.w;
  static double get _gap => 0.5.w;
  static double get width => 2 * _barWidth + _gap;

  /// The bars' room, with that for a pill over the tallest.
  static double get height => 72.h;

  /// How tall a bar of [share] is: one with anything at all shows.
  static double heightOf(double share) =>
      share <= 0 ? 0 : math.max(share * 53.h, 4.w);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _bar(up, upColor),
        SizedBox(width: _gap),
        _bar(down, downColor),
      ],
    ),
  );

  Widget _bar(double share, Color color) => Container(
    width: _barWidth,
    height: heightOf(share),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(1.5.w),
    ),
  );
}
