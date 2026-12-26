import 'package:defyx_vpn/features/support/application/chat_view.dart';
import 'package:defyx_vpn/features/support/application/support_draft_provider.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_turn.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:defyx_vpn/features/support/presentation/chat_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_more_details.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_open_foot.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_reply_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_sender_message.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_steps.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_turn_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The greeting and the messages, newest at the bottom, then what the person
/// can do now ([ChatTurnPanel]), the three steps and "More details" (what
/// the chat may use, that the answers come from AI). Without the support
/// form, the open conversation's foot instead ([ChatOpenFoot]). As tall as
/// the messages, up to the height the card is given.
class ChatConversation extends ConsumerWidget {
  const ChatConversation({
    super.key,
    required this.view,
    required this.desk,
    required this.actions,
    this.topInset = 0,
  });

  final ChatView view;
  final SupportDesk desk;
  final ChatActions actions;

  /// The height at the top that a button lies over. The messages scroll
  /// under it; only the first one, scrolled to, stops below it.
  final double topInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = view.chat;
    final draft = ref.watch(supportDraftProvider);
    final turn = chatTurnOf(
      chat,
      desk,
      now: DateTime.now(),
      sending: view.outbox.isNotEmpty,
      writing: draft.writing,
    );
    final reply = _replyToRate(turn);
    final items = _items(AppLocalizations.of(context), turn, reply);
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
        if (turn == ChatTurn.open)
          ChatOpenFoot(
            view: view,
            actions: actions,
            // Once there is a question to open it about (the server needs
            // one), not beside the reply's own ticket chip, and not once a
            // person has it.
            offersTicket:
                chat.ticket == null &&
                !_supportHasLatest &&
                chat.messages.any((entry) => entry is UserEntry) &&
                (reply == null || !ChatReplyActions.asks(reply)),
          )
        else if (_step(turn, draft) case final step?)
          ChatSteps(current: step, onTicket: turn.onTicket),
        const ChatMoreDetails(),
      ],
    );
  }

  bool get _supportHasLatest =>
      view.chat.lastReply?.supportForwarded == true ||
      (view.chat.messages.isNotEmpty && view.chat.messages.last is StaffEntry);

  /// The newest reply, while "Solved / Not solved" belongs under it.
  AssistantEntry? _replyToRate(ChatTurn turn) =>
      view.canSend &&
          !_supportHasLatest &&
          !turn.onTicket &&
          turn != ChatTurn.ask
      ? view.chat.lastReply
      : null;

  /// Whether they are adding what they forgot to the ticket.
  bool _adds(SupportDraft draft) =>
      draft.open && openTicketOf(view.chat, desk)?.canAddDetails == true;

  /// Where the person is; nothing once the last question is settled.
  SupportStep? _step(ChatTurn turn, SupportDraft draft) => switch (turn) {
    ChatTurn.open || ChatTurn.done => null,
    ChatTurn.ask => draft.step(min: minQuestionLength),
    ChatTurn.followUp || ChatTurn.ticketReply => draft.step(),
    ChatTurn.wait || ChatTurn.forwarded => SupportStep.wait,
    // "I forgot something" goes through the steps once more.
    ChatTurn.ticketWait => _adds(draft) ? draft.step() : SupportStep.wait,
  };

  List<Widget> _items(
    AppLocalizations l10n,
    ChatTurn turn,
    AssistantEntry? reply,
  ) {
    final chat = view.chat;
    final open = turn == ChatTurn.open;
    return [
      AssistantMessage(
        text: open ? l10n.assistantGreeting : l10n.supportFormGreeting,
      ),
      for (final entry in [...chat.messages, ...otherTicketEntries(chat, desk)])
        ChatEntryView(
          key: ValueKey(entry.id),
          entry: entry,
          tickets: actions.tickets,
        ),
      if (reply != null)
        ChatReplyActions(
          reply: reply,
          enabled: !view.acting,
          onSolved: () => actions.markSolved(reply.messageId),
          onTicket: () => actions.openTicket(reply.messageId, waits: !open),
          tickets: actions.tickets,
          onGetPremium: actions.getPremium,
        ),
      for (final text in view.outbox) UserBubble(text: text, pending: true),
      if (chat.line case final line?)
        AssistantMessage(
          key: const ValueKey('chat-line'),
          text: [
            l10n.assistantInLine(line.position, line.minutes),
            if (!actions.tickets) l10n.assistantInLineFree,
          ].join(' '),
          muted: true,
        )
      else if (chat.waiting) ...[
        AssistantMessage(
          key: const ValueKey('chat-typing'),
          text: l10n.assistantTyping,
          muted: true,
        ),
        if (!open) ChatNote(lines: [l10n.supportFormQuestionSent]),
      ],
      ChatTurnPanel(
        key: const ValueKey('chat-turn'),
        turn: turn,
        desk: desk,
        ticket: openTicketOf(chat, desk),
        ownTicket: chat.ticket != null,
        actions: actions,
      ),
    ];
  }
}
