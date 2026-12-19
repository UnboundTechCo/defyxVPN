import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';

/// The nav bar's tabs, left to right in every locale: the VPN tab, then the
/// icon tabs sharing what it leaves. While [vpnSelected] the VPN tab is the
/// labelled pill; otherwise it folds into an icon tab, so the five share
/// the bar equally. It eases from one to the other, unless the system asks
/// for no motion.
class NavBarTabs extends StatelessWidget {
  const NavBarTabs({
    super.key,
    required this.vpnSelected,
    required this.vpn,
    required this.tabs,
  });

  final bool vpnSelected;

  /// The VPN tab for an expansion from 0 (icon tab) to 1 (pill).
  final Widget Function(double expansion) vpn;
  final List<Widget> tabs;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return LayoutBuilder(
      builder: (context, constraints) => TweenAnimationBuilder<double>(
        tween: Tween(end: vpnSelected ? 1 : 0),
        duration: still ? Duration.zero : NavBarMetrics.pillMotion,
        curve: Curves.easeOutCubic,
        builder: (context, expansion, _) => Row(
          textDirection: TextDirection.ltr,
          children: [
            SizedBox(
              width: NavBarMetrics.vpnTabWidth(constraints.maxWidth, expansion),
              child: vpn(expansion),
            ),
            SizedBox(width: NavBarMetrics.vpnTabGap(expansion)),
            for (final tab in tabs) Expanded(child: tab),
          ],
        ),
      ),
    );
  }
}
