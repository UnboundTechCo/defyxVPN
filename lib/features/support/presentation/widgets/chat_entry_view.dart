import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_bubble.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_avatars.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_colors.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_sender_message.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// An entry of the chat as a message or a note.
class ChatEntryView extends StatelessWidget {
  const ChatEntryView({super.key, required this.entry, required this.tickets});

  final ChatEntry entry;

  /// Whether the user may open tickets (Premium): the notes in place of
  /// unseen replies offer one only then.
  final bool tickets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (entry) {
      UserEntry(:final text) => UserBubble(text: text),
      AssistantEntry(:final status, :final text, :final supportForwarded) =>
        AssistantMessage(
          text: supportForwarded
              ? l10n.assistantForwarded
              : text ?? replyNote(l10n, status, tickets: tickets),
          muted: status != ReplyStatus.answered || text == null,
        ),
      StaffEntry(:final text) => SenderMessage(
        name: l10n.assistantSupportTeam,
        avatar: const StaffAvatar(),
        nameColor: ChatColors.staff,
        text: text,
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

/// What the chat says in place of a reply the user does not see. Only users
/// who may open tickets ([tickets]) are told to open one.
String replyNote(
  AppLocalizations l10n,
  ReplyStatus status, {
  required bool tickets,
}) => switch ((status, tickets)) {
  (ReplyStatus.held, true) => l10n.assistantHeld,
  (ReplyStatus.held, false) => l10n.assistantHeldFree,
  (ReplyStatus.busy, true) => l10n.assistantBusy,
  (ReplyStatus.busy, false) => l10n.assistantBusyFree,
  (ReplyStatus.answered || ReplyStatus.failed, true) => l10n.assistantFailed,
  (ReplyStatus.answered || ReplyStatus.failed, false) =>
    l10n.assistantFailedFree,
};
