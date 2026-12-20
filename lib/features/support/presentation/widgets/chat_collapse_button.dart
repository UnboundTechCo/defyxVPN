import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The chevron at the top of the chat card that closes the chat: at its
/// start corner (left, or right in right-to-left languages), above the
/// messages, and it stays there while they scroll.
class ChatCollapseButton extends StatelessWidget {
  const ChatCollapseButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 4.h, start: 8.w),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          button: true,
          label: AppLocalizations.of(context).close,
          excludeSemantics: true,
          child: TvFocusable(
            key: const ValueKey('assistant-close'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 28.w,
                color: ChatColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
