import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Fades [child] in as it rises into place, the [order]-th part a little
/// after the one before, the first time it shows.
class InsightsEntrance extends StatelessWidget {
  const InsightsEntrance({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  static const int _stepMs = 70;
  static const int _ms = 450;

  @override
  Widget build(BuildContext context) {
    if (InsightsStyle.still(context)) return child;
    final wait = order * _stepMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: wait + _ms),
      curve: Interval(wait / (wait + _ms), 1, curve: InsightsStyle.curve),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 16.h),
          child: child,
        ),
      ),
    );
  }
}
