import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A round button at the bottom of a story (Figma: the grey bell and the
/// pink heart).
class StoryCircleButton extends StatelessWidget {
  const StoryCircleButton({
    super.key,
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
    this.focusNode,
    this.selected,
  });

  static const Color likeColor = Color(0xFFFF2D55);
  static const Color muteColor = Color(0xFFC0C0C0);
  static const double size = 66;

  final Color color;
  final String icon;
  final String label;
  final VoidCallback onTap;
  final FocusNode? focusNode;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      selected: selected,
      child: TvFocusable(
        focusNode: focusNode,
        onTap: onTap,
        shape: BoxShape.circle,
        child: Container(
          width: size.w,
          height: size.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: SvgPicture.asset(
            'assets/icons/$icon.svg',
            width: 24.w,
            height: 24.w,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

/// The white "Read more ↘" button of a story with a link (Figma Story#4).
class StoryReadMoreButton extends StatelessWidget {
  const StoryReadMoreButton({
    super.key,
    required this.label,
    required this.onTap,
    this.focusNode,
  });

  final String label;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(100.r);
    return Semantics(
      link: true,
      child: TvFocusable(
        focusNode: focusNode,
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: 196.w,
          height: StoryCircleButton.size.w,
          decoration: BoxDecoration(color: Colors.white, borderRadius: radius),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 48.w),
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: Colors.black,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    height: 24 / 14,
                  ),
                ),
              ),
              Positioned(
                right: 20.w,
                child: SvgPicture.asset(
                  'assets/icons/story_read_more.svg',
                  width: 24.w,
                  height: 24.w,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
