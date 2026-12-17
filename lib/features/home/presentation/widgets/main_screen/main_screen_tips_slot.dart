import 'package:defyx_vpn/features/home/presentation/widgets/tips/tips_slider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Where the main screen's tips card sits, in its Stack: a fixed gap above
/// the nav bar on every device or, while the Defyx Assistant's button
/// shows ([besideAssistant]), beside it and level with its bottom.
class MainScreenTipsSlot extends StatelessWidget {
  const MainScreenTipsSlot({
    super.key,
    required this.besideAssistant,
    this.child = const TipsSlider(),
  });

  final bool besideAssistant;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 24.w,
    right: besideAssistant ? NavBarMetrics.assistantButtonStrip : 24.w,
    bottom: besideAssistant
        ? NavBarMetrics.assistantButtonBottom(context)
        : NavBarMetrics.coveredHeight(context) + 15.h,
    child: child,
  );
}
