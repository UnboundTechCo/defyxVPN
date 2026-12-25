import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_slider.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The config navigator (Figma "Defyx", node 2974-4228): a panel as wide as
/// the nav bar that rises from behind it while connected. Like the bar, it
/// is laid out left to right in every language.
class ConfigNavPanel extends StatelessWidget {
  const ConfigNavPanel({
    super.key,
    required this.nav,
    required this.onMove,
    required this.tuck,
  });

  final ConfigNav nav;
  final Future<bool> Function(ConfigMove move) onMove;

  /// How far it reaches down behind the nav bar.
  final double tuck;

  /// How much of it shows above the nav bar.
  static double get visibleHeight => ConfigNavSlider.height;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: visibleHeight + tuck,
        alignment: Alignment.topCenter,
        padding: EdgeInsets.only(left: 16.r, right: 22.r),
        decoration: BoxDecoration(
          color: ConfigNavColors.panel,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: ConfigNavSlider(
          canGoBack: nav.canGoBack,
          config: nav.config,
          group: nav.group,
          onMove: onMove,
          textDirection: textDirection,
        ),
      ),
    );
  }
}
