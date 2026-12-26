import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The bubble over the config navigator, pointing down at its thumb on the
/// way onward: which config, or group, is in use out of how many, as in
/// "2/499". It fades in with a [count] and out without one.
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
            : Column(
                key: const ValueKey('config-nav-bubble'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.r,
                      vertical: 7.r,
                    ),
                    decoration: BoxDecoration(
                      color: ConfigNavColors.bubble,
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: _words(count),
                  ),
                  ClipPath(
                    clipper: const _PointDown(),
                    child: SizedBox(
                      width: 6.r,
                      height: 3.r,
                      child: const ColoredBox(color: ConfigNavColors.bubble),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  static Widget _words(ConfigNavCount count) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '${count.at}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: '/${count.of}'),
      ],
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    softWrap: false,
    style: TextStyle(
      color: ConfigNavColors.bubbleText,
      fontFamily: AppTheme.fontFamily,
      fontSize: 10.5.sp,
      fontWeight: FontWeight.w300,
      height: 1,
    ),
  );
}

/// The bubble's tip.
class _PointDown extends CustomClipper<Path> {
  const _PointDown();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width, 0)
    ..lineTo(size.width / 2, size.height)
    ..close();

  @override
  bool shouldReclip(_PointDown oldClipper) => false;
}
