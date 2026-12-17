import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_input_bar.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_presets.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_reply_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_sender_message.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_banner.dart';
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
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: ListView(
            reverse: true,
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 6.h),
            children: items.reversed.toList(),
          ),
        ),
        if (chat.ticket != null) const ChatTicketBanner(),
        if (presets) ...[
          SizedBox(height: 4.h),
          ChatPresets(enabled: view.canSend && !view.acting, onPick: onSend),
        ],
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
          child: ChatInputBar(
            canSend: view.canSend && !view.acting,
            onSend: onSend,
          ),
        ),
      ],
    );
  }
}
