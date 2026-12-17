import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the chat's text field: the answers are written by AI, can be wrong,
/// and we can't take responsibility for them.
class ChatAiNotice extends StatelessWidget {
  const ChatAiNotice({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
    child: Text(
      AppLocalizations.of(context).assistantAiNotice,
      key: const ValueKey('chat-ai-notice'),
      textAlign: TextAlign.center,
      style: TextStyle(
        color: ChatColors.inkMuted,
        fontSize: 10.sp,
        height: 1.35,
      ),
    ),
  );
}
