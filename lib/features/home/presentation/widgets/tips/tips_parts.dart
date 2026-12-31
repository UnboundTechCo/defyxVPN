import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The tips card's icon and "Tips" label.
class TipsHeader extends StatelessWidget {
  const TipsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TIPS icon and text
        Image.asset(
          'assets/icons/messages.png',
          width: 33.w,
          height: 33.h,
          excludeFromSemantics: true,
        ),
        SizedBox(width: 12.w),
        Text(
          l10n.tips,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

/// One dot per tip; the current one is wider and brighter.
class TipsDots extends StatelessWidget {
  const TipsDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        count,
        (index) => Container(
          margin: EdgeInsetsDirectional.only(start: 4.w),
          width: index == current ? 16.w : 6.w,
          height: 6.h,
          decoration: BoxDecoration(
            color: index == current
                ? Colors.white
                : Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
      ),
    );
  }
}

/// The card's height for content [measured] high (null before it is
/// measured): the content plus [overhead] and the border, at least
/// [minHeight].
double tipsCardHeight({
  required double? measured,
  required double minHeight,
  required double overhead,
  required double borderWidth,
}) => measured == null
    ? minHeight
    : (measured + overhead + 2 * borderWidth).clamp(minHeight, double.infinity);
