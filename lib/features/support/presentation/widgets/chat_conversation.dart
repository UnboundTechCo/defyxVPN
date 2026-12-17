import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_input_bar.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_reply_actions.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The messages, newest at the bottom, and the field to write in.
class ChatConversation extends StatelessWidget {
  const ChatConversation({
    super.key,
    required this.view,
    required this.onSend,
    required this.onSolved,
    required this.onTicket,
  });

  final ChatView view;
  final Future<bool> Function(String text) onSend;
  final void Function(int messageId) onSolved;
  final void Function(int messageId) onTicket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = view.chat;
    final reply = chat.lastReply;
    final items = <Widget>[
      if (chat.messages.isEmpty)
        ChatBubble(
          text: l10n.assistantGreeting,
          mine: false,
          label: l10n.assistantTitle,
        ),
      for (final entry in chat.messages)
        ChatEntryView(key: ValueKey(entry.id), entry: entry),
      if (reply != null && view.canSend)
        ChatReplyActions(
          reply: reply,
          enabled: !view.acting,
          onSolved: () => onSolved(reply.messageId),
          onTicket: () => onTicket(reply.messageId),
        ),
      for (final text in view.outbox)
        ChatBubble(text: text, mine: true, muted: true),
      if (chat.waiting)
        ChatBubble(
          key: const ValueKey('chat-typing'),
          text: l10n.assistantTyping,
          mine: false,
          muted: true,
        ),
    ];
    return Column(
      children: [
        Expanded(
          child: ListView(
            reverse: true,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            children: items.reversed.toList(),
          ),
        ),
        if (chat.ticket != null) const _TicketBanner(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: ChatInputBar(
            canSend: view.canSend && !view.acting,
            onSend: onSend,
          ),
        ),
      ],
    );
  }
}

class _TicketBanner extends StatelessWidget {
  const _TicketBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chat-ticket-banner'),
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: ChatColors.staff,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.support_agent, color: ChatColors.staffLabel, size: 18.w),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              AppLocalizations.of(context).assistantTicketBanner,
              style: TextStyle(color: Colors.white, fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }
}
