import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// An entry of the chat as a bubble or a note.
class ChatEntryView extends StatelessWidget {
  const ChatEntryView({super.key, required this.entry});

  final ChatEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (entry) {
      UserEntry(:final text) => ChatBubble(text: text, mine: true),
      AssistantEntry(:final status, :final text) => ChatBubble(
        text: text ?? replyNote(l10n, status),
        mine: false,
        label: l10n.assistantTitle,
        muted: status != ReplyStatus.answered || text == null,
      ),
      StaffEntry(:final text) => ChatBubble(
        text: text,
        mine: false,
        label: l10n.assistantSupportTeam,
        labelColor: ChatColors.staffLabel,
        color: ChatColors.staff,
      ),
      TicketEntry(:final ticket) => ChatNote(
        lines: [
          l10n.assistantTicketOpened(ticket.id, ticket.title),
          if (ticket.status == 'closed') l10n.assistantTicketClosed(ticket.id),
        ],
      ),
    };
  }
}

/// What the chat says in place of a reply the user does not see.
String replyNote(AppLocalizations l10n, ReplyStatus status) => switch (status) {
  ReplyStatus.held => l10n.assistantHeld,
  ReplyStatus.busy => l10n.assistantBusy,
  ReplyStatus.answered || ReplyStatus.failed => l10n.assistantFailed,
};
