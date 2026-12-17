import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_chip.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_chip.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the newest reply: "Solved / Not solved, open a ticket", or "Open a
/// ticket" when the reply was not shown. Without Premium, the ticket chip
/// offers Premium instead ([ChatTicketChip]).
class ChatReplyActions extends StatelessWidget {
  const ChatReplyActions({
    super.key,
    required this.reply,
    required this.enabled,
    required this.onSolved,
    required this.onTicket,
    required this.tickets,
    required this.onGetPremium,
  });

  final AssistantEntry reply;
  final bool enabled;
  final VoidCallback onSolved;
  final VoidCallback onTicket;

  /// Whether the user may open tickets (Premium).
  final bool tickets;
  final VoidCallback onGetPremium;

  /// Whether [reply] still waits for the user's answer, rather than a thanks.
  static bool asks(AssistantEntry reply) =>
      !(reply.status == ReplyStatus.answered && reply.solved == true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!asks(reply)) return ChatNote(lines: [l10n.assistantThanks]);
    final answered = reply.status == ReplyStatus.answered;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 40.w, top: 2.h, bottom: 8.h),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          if (answered)
            ChatChip(
              label: l10n.assistantSolved,
              onTap: enabled ? onSolved : null,
            ),
          ChatTicketChip(
            tickets: tickets,
            notSolved: answered,
            filled: reply.ticketOffered || !answered,
            enabled: enabled,
            onTicket: onTicket,
            onGetPremium: onGetPremium,
          ),
        ],
      ),
    );
  }
}
