import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/fade_on_scroll.dart';
import 'package:defyx_vpn/shared/widgets/buttons/round_close_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The top row of both Premium pages: [leading] on the left and the title in
/// the middle, at the same height whatever [leading] is. [leading] stays on
/// the left in RTL locales too, as menus never change sides.
class PremiumHeader extends StatelessWidget {
  const PremiumHeader({super.key, required this.title, required this.leading});

  final String title;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Full width, so the title is centred on the page.
        SizedBox(
          width: double.infinity,
          child: Center(heightFactor: 1, child: PremiumHeading(title: title)),
        ),
        Positioned.fill(
          child: Align(alignment: Alignment.centerLeft, child: leading),
        ),
      ],
    );
  }
}

/// The landing page's top row, with the close button. On touch screens the
/// button fades out as the page scrolls ([scroll]); on TV, where focus
/// starts on it, it stays.
class PremiumLandingHeader extends StatelessWidget {
  const PremiumLandingHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.scroll,
  });

  final String title;
  final VoidCallback onClose;
  final ScrollController? scroll;

  @override
  Widget build(BuildContext context) {
    return PremiumHeader(
      title: title,
      leading: FadeOnScroll(
        scroll: scroll,
        distance: 32.h,
        enabled: !TvSupport.isTv,
        // The nav bar is covered here, so on TV focus starts on it.
        child: RoundCloseButton(
          key: const ValueKey('premium-close'),
          onTap: onClose,
          autofocus: TvSupport.isTv,
        ),
      ),
    );
  }
}

/// The "Premium" title with the crown over its first letter.
class PremiumHeading extends StatelessWidget {
  const PremiumHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 40.sp,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
        PositionedDirectional(
          top: -13.h,
          start: 0,
          child: AppIcons.crown(width: 22.w, height: 22.w),
        ),
      ],
    );
  }
}

/// A ticked pill naming one premium feature, with an optional small [note]
/// after the name (e.g. that everyone gets it for now).
class PremiumFeatureBadge extends StatelessWidget {
  const PremiumFeatureBadge({super.key, required this.label, this.note});

  final String label;
  final String? note;

  static const _background = Color(0xFF354B49);
  static const _checkColor = Color(0xFF9EDDA0);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(7.w, 6.h, 12.w, 6.h),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 14.sp, color: _checkColor),
          SizedBox(width: 3.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                height: 1.2,
              ),
            ),
          ),
          if (note != null) ...[
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: _checkColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Text(
                note!,
                style: TextStyle(
                  color: _checkColor,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
