import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A chip under the chat: a ready-made question, or "Solved / Not solved".
/// [filled]: the one to take, in black.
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
        foregroundColor: filled ? Colors.white : ChatColors.ink,
        backgroundColor: filled ? ChatColors.mine : Colors.transparent,
        disabledForegroundColor: filled ? Colors.white70 : ChatColors.inkMuted,
        disabledBackgroundColor: filled
            ? ChatColors.mine.withValues(alpha: 0.5)
            : Colors.transparent,
        side: BorderSide(
          color: filled
              ? Colors.transparent
              : ChatColors.line.withValues(alpha: enabled ? 1 : 0.4),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        minimumSize: Size(0, 36.h),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        // The button's own style would drop the app's font.
        textStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
      child: Text(label.toUpperCase()),
    );
  }
}
