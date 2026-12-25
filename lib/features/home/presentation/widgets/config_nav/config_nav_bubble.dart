import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The bubble over the config navigator while its thumb is dragged onward:
/// which config, or group, is in use out of how many, as in "2/5". It fades
/// in with a [count] and out without one.
class ConfigNavBubble extends StatelessWidget {
  const ConfigNavBubble({super.key, required this.count});

  final ConfigNavCount? count;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: AnimationService().adjustDuration(
          const Duration(milliseconds: 180),
        ),
        child: count == null
            ? const SizedBox.shrink()
            : Container(
                key: const ValueKey('config-nav-bubble'),
                padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 7.r),
                decoration: BoxDecoration(
                  color: ConfigNavColors.thumb,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  '${count.at}/${count.of}',
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
      ),
    );
  }
}
