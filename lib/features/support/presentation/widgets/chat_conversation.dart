import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_input_bar.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_presets.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_reply_actions.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The greeting and the messages, newest at the bottom, then the ready-made
/// questions and the field to write in. As tall as the messages, up to the
/// height the card is given.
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
    final replyActions = reply != null && view.canSend ? reply : null;
    // Not beside "Solved / Not solved", and not once a person has the
    // ticket.
    final presets =
        chat.ticket == null &&
        (replyActions == null || !ChatReplyActions.asks(replyActions));
    final items = <Widget>[
      AssistantMessage(text: l10n.assistantGreeting),
      for (final entry in chat.messages)
        ChatEntryView(key: ValueKey(entry.id), entry: entry),
      if (replyActions != null)
        ChatReplyActions(
          reply: replyActions,
          enabled: !view.acting,
          onSolved: () => onSolved(replyActions.messageId),
          onTicket: () => onTicket(replyActions.messageId),
        ),
      for (final text in view.outbox) UserBubble(text: text, pending: true),
      if (chat.waiting)
        AssistantMessage(
          key: const ValueKey('chat-typing'),
          text: l10n.assistantTyping,
          muted: true,
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ListView(
            reverse: true,
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
            children: items.reversed.toList(),
          ),
        ),
        if (chat.ticket != null) const _TicketBanner(),
        if (presets) ...[
          SizedBox(height: 6.h),
          ChatPresets(enabled: view.canSend && !view.acting, onPick: onSend),
        ],
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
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
        color: ChatColors.staffTint,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.support_agent, color: ChatColors.staff, size: 18.w),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              AppLocalizations.of(context).assistantTicketBanner,
              style: TextStyle(color: ChatColors.ink, fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }
}
