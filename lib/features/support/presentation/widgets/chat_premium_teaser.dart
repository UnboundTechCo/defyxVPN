import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_sender_message.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// In place of the chat for users without Premium: an example of what the
/// assistant does, faded and marked as an example, what Premium brings
/// (AI answers and tickets to the team) and the way to get it.
class ChatPremiumTeaser extends StatelessWidget {
  const ChatPremiumTeaser({super.key, required this.onGetPremium});

  final VoidCallback onGetPremium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      key: const ValueKey('chat-premium-teaser'),
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.assistantTeaserExample.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ChatColors.inkMuted,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 8.h),
          // Shown, not used: nothing in it can be tapped.
          ExcludeSemantics(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    UserBubble(text: l10n.assistantTeaserQuestion),
                    SizedBox(height: 12.h),
                    AssistantMessage(text: l10n.assistantTeaserAnswer),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            l10n.assistantPremiumOnly,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ChatColors.ink,
              fontSize: 13.sp,
              height: 1.45,
            ),
          ),
          SizedBox(height: 16.h),
          Center(
            child: FilledButton(
              key: const ValueKey('chat-teaser-get-premium'),
              onPressed: onGetPremium,
              style: FilledButton.styleFrom(
                backgroundColor: ChatColors.mine,
                foregroundColor: ChatColors.onMine,
                shape: const StadiumBorder(),
              ),
              child: Text(l10n.assistantGetPremium),
            ),
          ),
        ],
      ),
    );
  }
}
