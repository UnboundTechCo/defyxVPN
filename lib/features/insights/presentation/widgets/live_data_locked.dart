import 'package:defyx_vpn/features/insights/domain/traffic.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/traffic_curves.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What lies behind the lock on the live data usage: faint curves that only
/// hint at a chart. They are the same for everybody, not the user's own.
class LiveDataLocked extends StatelessWidget {
  const LiveDataLocked({super.key});

  static const _color = Color(0x0FFFFFFF);

  static const List<Traffic> _steps = [
    (up: 20, down: 35),
    (up: 45, down: 80),
    (up: 25, down: 55),
    (up: 60, down: 100),
    (up: 35, down: 70),
  ];

  @override
  Widget build(BuildContext context) => Padding(
    // Where the chart has its curves.
    padding: EdgeInsets.only(top: 3.h),
    child: SizedBox(
      height: 55.h,
      width: double.infinity,
      child: const CustomPaint(
        painter: TrafficCurves(_steps, upColor: _color, downColor: _color),
      ),
    ),
  );
}
