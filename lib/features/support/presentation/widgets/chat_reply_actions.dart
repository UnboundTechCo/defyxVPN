import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the newest reply: "Solved / Not solved, open a ticket", or "Open a
/// ticket" when the reply was not shown.
class ChatReplyActions extends StatelessWidget {
  const ChatReplyActions({
    super.key,
    required this.reply,
    required this.enabled,
    required this.onSolved,
    required this.onTicket,
  });

  final AssistantEntry reply;
  final bool enabled;
  final VoidCallback onSolved;
  final VoidCallback onTicket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answered = reply.status == ReplyStatus.answered;
    if (answered && reply.solved == true) {
      return ChatNote(lines: [l10n.assistantThanks]);
    }
    final ticketLabel = answered
        ? l10n.assistantNotSolved
        : l10n.assistantOpenTicket;
    return Padding(
      padding: EdgeInsets.only(top: 4.h, bottom: 8.h),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          if (answered)
            OutlinedButton(
              onPressed: enabled ? onSolved : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: ChatColors.muted),
                shape: const StadiumBorder(),
              ),
              child: Text(l10n.assistantSolved),
            ),
          FilledButton(
            key: const ValueKey('chat-open-ticket'),
            onPressed: enabled ? onTicket : null,
            style: FilledButton.styleFrom(
              backgroundColor: reply.ticketOffered || !answered
                  ? ChatColors.staffLabel
                  : Colors.white,
              foregroundColor: Colors.black,
              shape: const StadiumBorder(),
            ),
            child: Text(ticketLabel),
          ),
        ],
      ),
    );
  }
}
