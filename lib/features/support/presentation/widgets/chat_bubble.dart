import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_text_direction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One of the user's messages: a white bubble at the end of the line.
/// [pending]: sent, not yet stored.
class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.text, this.pending = false});

  final String text;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(18.r);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        constraints: BoxConstraints(maxWidth: 250.w),
        margin: EdgeInsets.symmetric(vertical: 5.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: ChatColors.mine.withValues(alpha: pending ? 0.55 : 0.95),
          borderRadius: BorderRadiusDirectional.only(
            topStart: radius,
            topEnd: radius,
            bottomStart: radius,
            bottomEnd: Radius.circular(5.r),
          ),
        ),
        child: Text(
          text,
          textDirection: chatTextDirection(text),
          style: TextStyle(
            color: ChatColors.onMine,
            fontSize: 13.sp,
            height: 1.4,
          ),
        ),
      ),
    );
  }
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
