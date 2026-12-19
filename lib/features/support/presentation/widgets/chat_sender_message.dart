import 'package:defyx_vpn/features/support/presentation/widgets/chat_avatars.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_text_direction.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A message from the assistant or the support team: their picture, then
/// their name over the text. [muted]: a note from the app in place of an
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
      height: 1.45,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar,
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 3.h),
                Text(
                  name,
                  style: TextStyle(
                    color: nameColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 3.h),
                if (muted)
                  Text(text, style: style)
                else
                  SelectableText(
                    text,
                    style: style,
                    textDirection: chatTextDirection(text),
                  ),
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
