import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Colours of the chat, on its light glass card.
abstract final class ChatColors {
  /// Text on the glass.
  static const ink = Color(0xFF14172B);
  static const inkMuted = Color(0xA614172B);

  /// The user's bubbles, and the send button.
  static const mine = Colors.black;

  /// Outline of the chips (ready-made questions, Solved / Not solved).
  static const line = Color(0xFF1E2550);

  /// The support team's name, and the ticket banner.
  static const staff = Color(0xFF8A5A00);
  static const staffTint = Color(0x40FFC927);
}

/// One of the user's messages: a black bubble at the end of the line.
/// [pending]: sent, not yet stored.
class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.text, this.pending = false});

  final String text;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(16.r);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 260.w),
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 4.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
          decoration: BoxDecoration(
            color: ChatColors.mine.withValues(alpha: pending ? 0.5 : 1),
            borderRadius: BorderRadiusDirectional.only(
              topStart: radius,
              topEnd: radius,
              bottomStart: radius,
              bottomEnd: Radius.circular(4.r),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(color: Colors.white, fontSize: 13.sp, height: 1.4),
          ),
        ),
      ),
    );
  }
}

/// A message from the assistant or the support team: who wrote it, with
/// their picture, over the text. [muted]: a note from the app in place of an
/// answer.
class SenderMessage extends StatelessWidget {
  const SenderMessage({
    super.key,
    required this.name,
    required this.avatar,
    required this.text,
    this.nameColor = ChatColors.ink,
    this.muted = false,
  });

  final String name;
  final Widget avatar;
  final String text;
  final Color nameColor;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: muted ? ChatColors.inkMuted : ChatColors.ink,
      fontSize: 13.sp,
      height: 1.4,
      fontStyle: muted ? FontStyle.italic : FontStyle.normal,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 30.w, child: avatar),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: nameColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                if (muted)
                  Text(text, style: style)
                else
                  SelectableText(text, style: style),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A message from the Defyx Assistant.
class AssistantMessage extends StatelessWidget {
  const AssistantMessage({super.key, required this.text, this.muted = false});

  final String text;
  final bool muted;

  @override
  Widget build(BuildContext context) => SenderMessage(
    name: AppLocalizations.of(context).assistantName,
    avatar: const AssistantAvatar(),
    text: text,
    muted: muted,
  );
}

/// The Defyx robot's head.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/assistant_avatar.png',
    width: 30.w,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

/// The support team's picture.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 24.w,
    height: 24.w,
    decoration: const BoxDecoration(
      color: ChatColors.staffTint,
      shape: BoxShape.circle,
    ),
    child: Icon(Icons.support_agent, color: ChatColors.staff, size: 16.w),
  );
}

/// A line across the chat, such as "Ticket #12 opened".
class ChatNote extends StatelessWidget {
  const ChatNote({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
      child: Column(
        children: [
          for (final line in lines)
            Text(
              line,
              textAlign: TextAlign.center,
              style: TextStyle(color: ChatColors.inkMuted, fontSize: 12.sp),
            ),
        ],
      ),
    );
  }
}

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
