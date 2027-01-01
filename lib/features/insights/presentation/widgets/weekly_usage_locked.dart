import 'package:defyx_vpn/features/insights/presentation/widgets/usage_bars.dart';
import 'package:flutter/material.dart';

/// What lies behind the lock on the weekly usage: faint bars that only hint
/// at a chart. They are the same for everybody, not the user's own.
class WeeklyUsageLocked extends StatelessWidget {
  const WeeklyUsageLocked({super.key});

  static const _color = Color(0x0FFFFFFF);

  static const _bars = [
    (0.26, 0.36),
    (0.48, 0.68),
    (0.75, 0.99),
    (0.59, 0.82),
    (0.20, 0.26),
    (0.72, 1.0),
    (0.51, 0.70),
  ];

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.ltr,
    // Where the chart has its bars.
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final (up, down) in _bars)
        UsageBars(up: up, down: down, upColor: _color, downColor: _color),
    ],
  );
}
