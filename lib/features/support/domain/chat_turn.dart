import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';

/// Whose turn it is, and so what the foot of the chat shows.
enum ChatTurn {
  /// The chat from before the support form: a text field, always.
  open,

  /// Nothing asked yet, or "New question": the form.
  ask,

  /// The question is sent: no text field until its answer comes.
  wait,

  /// The assistant answered: one more message about the same question.
  followUp,

  /// The support team has the question, without a ticket.
  forwarded,

  /// The last question is settled, or from another day: "New question".
  done,

  /// The ticket is with support: no text field, "I forgot something" once.
  ticketWait,

  /// Support answered the ticket: one message, or "Solved".
  ticketReply;

  bool get onTicket => this == ticketWait || this == ticketReply;
}

/// Later than this, what someone writes is a new question, with its form.
const sameQuestion = Duration(hours: 12);

/// An open ticket sent from the website, the bot or the Mini App. Not one
/// the chat shows itself: the desk may still call that open once it closed.
DeskTicket? _otherTicket(AssistantChat chat, SupportDesk desk) {
  final other = desk.ticket;
  final known = chat.messages.any(
    (entry) => entry is TicketEntry && entry.ticket.id == other?.ticket.id,
  );
  return chat.ticket != null || known ? null : other;
}

/// The person's open ticket: the chat's own, or one from another client.
ChatTicket? openTicketOf(AssistantChat chat, SupportDesk desk) =>
    chat.ticket ?? _otherTicket(chat, desk)?.ticket;

/// The messages of an open ticket from another client.
List<ChatEntry> otherTicketEntries(AssistantChat chat, SupportDesk desk) =>
    _otherTicket(chat, desk)?.entries ?? const [];

/// The turn in [chat]. [sending]: a message is on its way. [writing]: the
/// person asked for a new question.
ChatTurn chatTurnOf(
  AssistantChat chat,
  SupportDesk desk, {
  required DateTime now,
  bool sending = false,
  bool writing = false,
}) {
  final ticket = openTicketOf(chat, desk);
  if (ticket != null) {
    if (!ticket.waits) return ChatTurn.open;
    return ticket.canReply && !sending
        ? ChatTurn.ticketReply
        : ChatTurn.ticketWait;
  }
  if (!desk.enabled) return ChatTurn.open;
  if (chat.waiting || sending) return ChatTurn.wait;
  if (chat.messages.isEmpty) return ChatTurn.ask;
  final turn = _afterAnswer(chat.messages, now);
  final offersNew = turn == ChatTurn.done || turn == ChatTurn.forwarded;
  return writing && offersNew ? ChatTurn.ask : turn;
}

ChatTurn _afterAnswer(List<ChatEntry> messages, DateTime now) {
  if (now.difference(messages.last.at) > sameQuestion) return ChatTurn.done;
  // The last answer, or a ticket closed since: its messages come after it.
  final settled = messages.lastWhere(
    (entry) => entry is AssistantEntry || entry is TicketEntry,
    orElse: () => messages.last,
  );
  if (settled is TicketEntry) return ChatTurn.done;
  if (messages.last is StaffEntry) return ChatTurn.followUp;
  return switch (settled) {
    AssistantEntry(supportForwarded: true) => ChatTurn.forwarded,
    AssistantEntry(status: ReplyStatus.answered, solved: true) => ChatTurn.done,
    _ => ChatTurn.followUp,
  };
}
