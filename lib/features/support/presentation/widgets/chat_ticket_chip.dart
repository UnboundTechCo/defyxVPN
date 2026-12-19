import 'package:defyx_vpn/features/support/presentation/widgets/chat_chip.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The chat's way to a person: "Open a ticket", which opens one in the chat,
/// for users with Premium ([tickets]); for everyone else, a chip that opens
/// the Premium screen in its place.
class ChatTicketChip extends StatelessWidget {
  const ChatTicketChip({
    super.key,
    required this.tickets,
    required this.enabled,
    required this.onTicket,
    required this.onGetPremium,
    this.notSolved = false,
    this.filled = true,
  });

  final bool tickets;
  final bool enabled;
  final VoidCallback onTicket;
  final VoidCallback onGetPremium;

  /// Under a shown answer: "Not solved, …".
  final bool notSolved;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = switch ((tickets, notSolved)) {
      (true, true) => l10n.assistantNotSolved,
      (true, false) => l10n.assistantOpenTicket,
      (false, true) => l10n.assistantNotSolvedPremium,
      (false, false) => l10n.assistantGetPremium,
    };
    return ChatChip(
      key: ValueKey(tickets ? 'chat-open-ticket' : 'chat-get-premium'),
      label: label,
      filled: filled,
      onTap: enabled ? (tickets ? onTicket : onGetPremium) : null,
    );
  }
}
