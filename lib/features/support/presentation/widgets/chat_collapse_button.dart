import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The chevron at the top of the chat card that closes the chat: at its
/// end corner (right, or left in right-to-left languages). It lies over the
/// messages, which scroll under it, on a shade that keeps it readable.
class ChatCollapseButton extends StatelessWidget {
  const ChatCollapseButton({super.key, required this.onTap});

  final VoidCallback onTap;

  /// How far down the card it reaches: at the top of the chat, the first
  /// message starts below it.
  static double get extent => 38.h;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 6.h, end: 12.w),
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: Semantics(
          button: true,
          label: AppLocalizations.of(context).close,
          excludeSemantics: true,
          onTap: onTap,
          child: TvFocusable(
            key: const ValueKey('assistant-close'),
            onTap: onTap,
            shape: BoxShape.circle,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: ChatColors.shade,
                shape: BoxShape.circle,
              ),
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
