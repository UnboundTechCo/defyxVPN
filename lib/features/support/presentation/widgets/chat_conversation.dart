import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_input_bar.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_more_details.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_reply_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_sender_message.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_banner.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_chip.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The greeting and the messages, newest at the bottom, then a way to a
/// person (a ticket, or Premium without it), the field to write in and
/// "More details" (what the chat may use, that the answers come from AI). As tall as the messages, up to the
/// height the card is given.
class ChatConversation extends StatelessWidget {
  const ChatConversation({
    super.key,
    required this.view,
    required this.onSend,
    required this.onSolved,
    required this.onTicket,
    required this.tickets,
    required this.onGetPremium,
    this.topInset = 0,
  });

  final ChatView view;
  final Future<bool> Function(String text) onSend;
  final void Function(int messageId) onSolved;

  /// Opens a ticket about the reply [messageId], or the latest question.
  final void Function(int? messageId) onTicket;

  /// Whether the user may open tickets (Premium).
  final bool tickets;
  final VoidCallback onGetPremium;

  /// The height at the top that a button lies over. The messages scroll
  /// under it; only the first one, scrolled to, stops below it.
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = view.chat;
    final reply = chat.lastReply;
    final supportHasLatest =
        reply?.supportForwarded == true ||
        (chat.messages.isNotEmpty && chat.messages.last is StaffEntry);
    final replyActions = view.canSend && !supportHasLatest ? reply : null;
    // Once there is a question to open it about (the server needs one), not
    // beside the reply's own ticket chip, and not once a person has it.
    final ticketRow =
        chat.ticket == null &&
        !supportHasLatest &&
        chat.messages.any((entry) => entry is UserEntry) &&
        (replyActions == null || !ChatReplyActions.asks(replyActions));
    final items = <Widget>[
      AssistantMessage(text: l10n.assistantGreeting),
      for (final entry in chat.messages)
        ChatEntryView(key: ValueKey(entry.id), entry: entry, tickets: tickets),
      if (replyActions != null)
        ChatReplyActions(
          reply: replyActions,
          enabled: !view.acting,
          onSolved: () => onSolved(replyActions.messageId),
          onTicket: () => onTicket(replyActions.messageId),
          tickets: tickets,
          onGetPremium: onGetPremium,
        ),
      for (final text in view.outbox) UserBubble(text: text, pending: true),
      if (chat.line case final line?)
        AssistantMessage(
          key: const ValueKey('chat-line'),
          text: [
            l10n.assistantInLine(line.position, line.minutes),
            if (!tickets) l10n.assistantInLineFree,
          ].join(' '),
          muted: true,
        )
      else if (chat.waiting)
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
            padding: EdgeInsets.fromLTRB(
              16.w,
              topInset > 0 ? topInset : 12.h,
              16.w,
              6.h,
            ),
            children: items.reversed.toList(),
          ),
        ),
        if (chat.ticket != null) const ChatTicketBanner(),
        if (ticketRow)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChatTicketChip(
                tickets: tickets,
                enabled: view.canSend && !view.acting,
                onTicket: () => onTicket(null),
                onGetPremium: onGetPremium,
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
          child: ChatInputBar(
            canSend: view.canSend && !view.acting,
            onSend: onSend,
          ),
        ),
        const ChatMoreDetails(),
      ],
    );
  }
}
