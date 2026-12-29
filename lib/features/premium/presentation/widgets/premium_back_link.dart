import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// "‹ BACK" at the top of a page inside a Premium section, to the step
/// before it; the header's arrow leaves the section. Faint and idle without
/// [onTap].
class PremiumBackLink extends StatelessWidget {
  const PremiumBackLink({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).back;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: TvFocusable(
          enabled: onTap != null,
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Opacity(
            opacity: onTap == null ? 0.4 : 1,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: 8.w,
                bottom: 8.w,
                end: 12.w,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/back_thin.svg',
                    width: 8.w,
                    height: 14.w,
                    matchTextDirection: true,
                    excludeFromSemantics: true,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.black,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
