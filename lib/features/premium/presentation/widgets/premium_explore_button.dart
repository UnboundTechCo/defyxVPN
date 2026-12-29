import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Premium page's way into the marketplace (Figma "NavMenu v2 -
/// Premium"): a white pill pinned to the bottom, its label centred in
/// capitals and a ↘ arrow at its right, laid out left to right in every
/// locale. It shrinks a little while pressed. Works with touch, a keyboard
/// and a TV remote.
class PremiumExploreButton extends StatefulWidget {
  const PremiumExploreButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  static const arrowIcon = 'assets/icons/arrow_down_right.svg';

  /// The pill's height and its distance from the safe area's bottom: the
  /// nav bar's, so it covers the bar it opens over (Figma "NavMenu v2 -
  /// Premium").
  static double get height => NavBarMetrics.barHeight(defaultTargetPlatform);
  static double get bottomGap => NavBarMetrics.bottomPadding.h;

  /// The nav bar's corners.
  static BorderRadius get radius => BorderRadius.circular(100.r);

  /// The space the content above leaves so its end clears the button.
  static double get clearance => bottomGap + height + 24.h;

  @override
  State<PremiumExploreButton> createState() => _PremiumExploreButtonState();
}

class _PremiumExploreButtonState extends State<PremiumExploreButton> {
  static const _press = Duration(milliseconds: 120);

  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final textDirection = Directionality.of(context);
    final height = PremiumExploreButton.height;
    final radius = PremiumExploreButton.radius;
    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: still ? Duration.zero : _press,
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.85 : 1,
            duration: still ? Duration.zero : _press,
            child: TvFocusable(
              onTap: widget.onTap,
              borderRadius: radius,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: radius,
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 56.w),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.label.toUpperCase(),
                            maxLines: 1,
                            textDirection: textDirection,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 28.w,
                        child: SvgPicture.asset(
                          PremiumExploreButton.arrowIcon,
                          width: 16.w,
                          height: 16.w,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
