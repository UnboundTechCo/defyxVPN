import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// "Defyx Assistant" and what it is for.
class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/support.svg',
                width: 28.w,
                height: 28.w,
                colorFilter: const ColorFilter.mode(
                  ChatColors.staffLabel,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: 10.w),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.assistantTitle,
                    style: TextStyle(
                      color: ChatColors.staffLabel,
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            l10n.assistantIntro,
            style: TextStyle(color: ChatColors.muted, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}
