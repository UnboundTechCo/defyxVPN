import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The ad box under the shield. [adsWidget] must be the same instance on
/// every build: it stays in one place in the tree and fades in and out,
/// rather than being disposed and recreated.
class MainScreenAdBox extends StatelessWidget {
  const MainScreenAdBox({
    super.key,
    required this.height,
    required this.visible,
    required this.adsWidget,
  });

  final double height;
  final bool visible;
  final Widget adsWidget;

  @override
  Widget build(BuildContext context) {
    // Ads are kept out of D-pad focus: the ad is a platform view that would
    // be an invisible focus stop for remote users.
    return ExcludeFocus(
      child: AnimatedOpacity(
        duration: AnimationService().adjustDuration(
          const Duration(milliseconds: 300),
        ),
        opacity: visible ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !visible, // Prevent touch events when hidden
          child: SizedBox(
            height: height,
            width: 336.w,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF19312F),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: adsWidget, // Always same widget instance, same position
            ),
          ),
        ),
      ),
    );
  }
}

/// The dark gradient over the top of the main screen while connected.
class HeaderShadow extends StatelessWidget {
  const HeaderShadow({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        duration: AnimationService().adjustDuration(
          const Duration(milliseconds: 300),
        ),
        opacity: visible ? 1.0 : 0.0,
        child: SizedBox(
          height: 150.h,
          child: GradientBox(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.7),
                Colors.black.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
