import 'package:defyx_vpn/features/support/application/support_draft_provider.dart';
import 'package:defyx_vpn/features/support/domain/chat_ticket.dart';
import 'package:defyx_vpn/features/support/domain/chat_turn.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:defyx_vpn/features/support/presentation/chat_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_chip.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_message_box.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_question_form.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_banner.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the person can do now, under the last message: ask with the form,
/// add to an answer, or, while an answer is on its way, nothing to write.
class ChatTurnPanel extends StatelessWidget {
  const ChatTurnPanel({
    super.key,
    required this.turn,
    required this.desk,
    required this.ticket,
    required this.ownTicket,
    required this.actions,
  });

  final ChatTurn turn;
  final SupportDesk desk;

  /// The open ticket, on a ticket's turn; [ownTicket]: opened in this chat.
  final ChatTicket? ticket;
  final bool ownTicket;
  final ChatActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final panel = switch (turn) {
      ChatTurn.open || ChatTurn.wait => null,
      ChatTurn.ask => ChatQuestionForm(desk: desk, onSend: actions.send),
      ChatTurn.followUp => ChatMessageBox(
        prompt: l10n.supportFormFollowUp,
        onSend: actions.send,
      ),
      ChatTurn.forwarded || ChatTurn.done => Align(
        alignment: AlignmentDirectional.centerStart,
        child: ChatChip(
          key: const ValueKey('chat-new-question'),
          label: l10n.supportFormNewQuestion,
          filled: turn == ChatTurn.done,
          onTap: actions.startWriting,
        ),
      ),
      ChatTurn.ticketWait || ChatTurn.ticketReply => _TicketTurn(
        ticket: ticket!,
        answered: turn == ChatTurn.ticketReply,
        onSend: (text) => actions.writeOn(ticket!, text, own: ownTicket),
        onForgot: actions.startWriting,
        onSolved: () => actions.closeTicket(ticket!),
      ),
    };
    if (panel == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: panel,
    );
  }
}

/// On an open ticket: support has it, and the person may add what they
/// forgot once; or support answered, and they may write once or close it.
class _TicketTurn extends ConsumerWidget {
  const _TicketTurn({
    required this.ticket,
    required this.answered,
    required this.onSend,
    required this.onForgot,
    required this.onSolved,
  });

  final ChatTicket ticket;
  final bool answered;
  final Future<bool> Function(String text) onSend;
  final VoidCallback onForgot;
  final VoidCallback onSolved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final writing = ref.watch(supportDraftProvider.select((d) => d.open));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChatTicketBanner(
          text: answered
              ? l10n.supportFormAnswered(ticket.id)
              : l10n.supportFormWaiting(ticket.id),
        ),
        SizedBox(height: 10.h),
        if (answered) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ChatChip(
              key: const ValueKey('chat-ticket-solved'),
              label: l10n.assistantSolved,
              onTap: onSolved,
            ),
          ),
          SizedBox(height: 10.h),
          ChatMessageBox(prompt: l10n.supportFormReplyPrompt, onSend: onSend),
        ] else if (ticket.canAddDetails && writing)
          ChatMessageBox(prompt: l10n.supportFormForgotPrompt, onSend: onSend)
        else if (ticket.canAddDetails)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ChatChip(
              key: const ValueKey('chat-forgot'),
              label: l10n.supportFormForgot,
              onTap: onForgot,
            ),
          ),
      ],
    );
  }
}
