import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A chip under the chat: "Solved", "Not solved", "Open a ticket" or "Get
/// Premium".
/// [filled]: the one to take, in white.
class ChatChip extends StatelessWidget {
  const ChatChip({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: filled ? ChatColors.onMine : ChatColors.ink,
        backgroundColor: filled ? ChatColors.mine : Colors.transparent,
        disabledForegroundColor: filled
            ? ChatColors.onMine.withValues(alpha: 0.6)
            : ChatColors.inkMuted,
        disabledBackgroundColor: filled
            ? ChatColors.mine.withValues(alpha: 0.4)
            : Colors.transparent,
        side: BorderSide(
          color: filled
              ? Colors.transparent
              : (enabled ? ChatColors.line : ChatColors.faintLine),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        minimumSize: Size(0, 36.h),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        // The button's own style would drop the app's font.
        textStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
      child: Text(label.toUpperCase()),
    );
  }
}
