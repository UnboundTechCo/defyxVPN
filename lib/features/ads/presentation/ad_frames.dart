import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// An AdMob ad: nothing may cover the ad (AdChoices icon, button), so the
/// "ADVERTISEMENT" label and countdown sit in a strip above it.
class AdMobAdFrame extends StatelessWidget {
  const AdMobAdFrame({
    super.key,
    required this.decoration,
    required this.radius,
    required this.countdownText,
    required this.showCountdown,
    required this.content,
  });

  final BoxDecoration decoration;
  final Radius radius;
  final String countdownText;
  final bool showCountdown;

  /// The ad, clipped to the given corners.
  final Widget Function(BorderRadius clip) content;

  @override
  Widget build(BuildContext context) {
    final box = decoration;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: box,
      child: Column(
        children: [
          SizedBox(
            height: 24.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Row(
                children: [
                  _stripText("ADVERTISEMENT"),
                  const Spacer(),
                  if (showCountdown) _stripText(countdownText),
                ],
              ),
            ),
          ),
          Expanded(child: content(BorderRadius.vertical(bottom: radius))),
        ],
      ),
    );
  }
}

/// An in-house ad: labels over the picture; the top edge holds the "tap to
/// learn more" cue, so ADVERTISEMENT sits bottom-right.
class InHouseAdFrame extends StatelessWidget {
  const InHouseAdFrame({
    super.key,
    required this.decoration,
    required this.radius,
    required this.countdownText,
    required this.showCountdown,
    required this.content,
  });

  final BoxDecoration decoration;
  final Radius radius;
  final String countdownText;
  final bool showCountdown;

  /// The ad, clipped to the given corners.
  final Widget Function(BorderRadius clip) content;

  @override
  Widget build(BuildContext context) {
    final box = decoration;
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: box,
          child: content(BorderRadius.all(radius)),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: _cornerTab(
            "ADVERTISEMENT",
            BorderRadius.only(
              bottomRight: radius,
              topLeft: Radius.circular(3.r),
            ),
          ),
        ),
        if (showCountdown)
          Positioned(
            bottom: 0,
            left: 0,
            child: _cornerTab(
              countdownText,
              BorderRadius.only(
                bottomLeft: radius,
                topRight: Radius.circular(3.r),
              ),
            ),
          ),
      ],
    );
  }
}

Widget _stripText(String text) => Text(
  text,
  style: TextStyle(
    color: Colors.white.withValues(alpha: 0.7),
    fontSize: 11.sp,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2,
  ),
);

Widget _cornerTab(String text, BorderRadius borderRadius) => Container(
  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
  decoration: BoxDecoration(
    color: Colors.black.withValues(alpha: 0.3),
    borderRadius: borderRadius,
  ),
  child: Text(
    text,
    style: TextStyle(
      color: Colors.white,
      fontSize: 12.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
  ),
);
