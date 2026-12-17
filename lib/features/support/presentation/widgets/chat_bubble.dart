import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Colours of the chat's bubbles, on the app's dark background.
abstract final class ChatColors {
  static const mine = Color(0xFF21AD86);
  static const assistant = Color(0x1AFFFFFF);
  static const staff = Color(0x2EFFC927);
  static const staffLabel = Color(0xFFFFC927);
  static const label = Color(0xB3FFFFFF);
  static const muted = Color(0xB3FFFFFF);
}

/// One message: the user's at the end of the line, everyone else's at the
/// start. [muted]: a note from the app, or a message still on its way.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.mine,
    this.label,
    this.labelColor = ChatColors.label,
    this.color,
    this.muted = false,
  });

  final String text;
  final bool mine;
  final String? label;
  final Color labelColor;
  final Color? color;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(16.r);
    final corner = Radius.circular(4.r);
    final style = TextStyle(
      color: muted ? ChatColors.muted : Colors.white,
      fontSize: 14.sp,
      height: 1.4,
      fontStyle: muted && !mine ? FontStyle.italic : FontStyle.normal,
    );
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 290.w),
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 4.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: (color ?? (mine ? ChatColors.mine : ChatColors.assistant))
                .withValues(alpha: muted && mine ? 0.5 : null),
            borderRadius: BorderRadiusDirectional.only(
              topStart: radius,
              topEnd: radius,
              bottomStart: mine ? radius : corner,
              bottomEnd: mine ? corner : radius,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null) ...[
                Text(
                  label!,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
              ],
              if (mine || muted)
                Text(text, style: style)
              else
                SelectableText(text, style: style),
            ],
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
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 24.w),
      child: Column(
        children: [
          for (final line in lines)
            Text(
              line,
              textAlign: TextAlign.center,
              style: TextStyle(color: ChatColors.muted, fontSize: 12.sp),
            ),
        ],
      ),
    );
  }
}
