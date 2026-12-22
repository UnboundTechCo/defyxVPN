import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/shared/widgets/low_frame_rate_ticker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A tab hanging from the top edge of the ad box that invites a tap, with an
/// arrow bobbing down towards the ad.
class AdClickCue extends StatefulWidget {
  const AdClickCue({super.key});

  @override
  State<AdClickCue> createState() => _AdClickCueState();
}

class _AdClickCueState extends State<AdClickCue>
    with LowFrameRateTickerProviderStateMixin {
  static const Color _brandYellow = Color(0xFFFFC927);
  static const Color _ink = Color(0xFF19312F);

  final AnimationService _animationService = AnimationService();
  late final AnimationController _bob;

  @override
  void initState() {
    super.initState();
    // Bobs for as long as the ad is shown (on Windows for its first seconds):
    // at a decorative frame rate.
    _bob = AnimationController(
      vsync: lowFrameRateVsync,
      duration: const Duration(milliseconds: 650),
    );
    _animationService.repeatDecoration(_bob);
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTouch =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final label = isTouch ? l10n.adTapToLearnMore : l10n.adClickToLearnMore;
    final bobDistance = 4.h;

    return Container(
      constraints: BoxConstraints(maxWidth: 300.w),
      padding: EdgeInsets.fromLTRB(14.w, 5.h, 10.w, 6.h),
      decoration: BoxDecoration(
        color: _brandYellow,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12.r),
          bottomRight: Radius.circular(12.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _ink,
                fontSize: 13.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          AnimatedBuilder(
            animation: _bob,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                0,
                Curves.easeInOut.transform(_bob.value) * bobDistance -
                    bobDistance / 2,
              ),
              child: child,
            ),
            child: Icon(
              Icons.keyboard_double_arrow_down_rounded,
              color: _ink,
              size: 18.sp,
            ),
          ),
        ],
      ),
    );
  }
}
