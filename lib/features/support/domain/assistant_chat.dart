/// The Defyx Assistant chat as the market backend returns it
/// (GET /support/assistant, docs/SUPPORT_APP_CHAT.md in market-backend).
class AssistantChat {
  const AssistantChat({
    required this.enabled,
    required this.waiting,
    required this.ticket,
    required this.messages,
  });

  static const off = AssistantChat(
    enabled: false,
    waiting: false,
    ticket: null,
    messages: [],
  );

  /// False: the chat is switched off, and the ticket form on the website is
  /// the way to reach support.
  final bool enabled;

  /// The assistant is answering: show it typing, and wait before sending.
  final bool waiting;

  /// An open ticket opened from the chat: messages go to the support team.
  final ChatTicket? ticket;

  /// Oldest first.
  final List<ChatEntry> messages;

  /// The newest assistant reply, which carries the "Solved / Not solved"
  /// buttons while no ticket is open.
  AssistantEntry? get lastReply {
    if (ticket != null) return null;
    final last = messages.isEmpty ? null : messages.last;
    return last is AssistantEntry ? last : null;
  }

  /// A person from the support team is in this chat: a ticket is open, a
  /// question was forwarded to them, or they wrote. Without Premium the chat
  /// still shows, so their answer is not lost.
  bool get withSupport =>
      ticket != null ||
      messages.any(
        (m) => m is StaffEntry || (m is AssistantEntry && m.supportForwarded),
      );

  factory AssistantChat.fromJson(Map<String, dynamic> json) {
    final ticket = json['ticket'];
    final messages = json['messages'];
    return AssistantChat(
      enabled: json['enabled'] == true,
      waiting: json['waiting'] == true,
      ticket: ticket is Map<String, dynamic>
          ? ChatTicket.fromJson(ticket)
          : null,
      messages: messages is List
          ? messages
                .whereType<Map<String, dynamic>>()
                .map(ChatEntry.fromJson)
                .whereType<ChatEntry>()
                .toList()
          : const [],
    );
  }
}

class ChatTicket {
  const ChatTicket({
    required this.id,
    required this.title,
    required this.status,
  });

  final int id;
  final String title;

  /// in_progress, answered or closed.
  final String status;

  factory ChatTicket.fromJson(Map<String, dynamic> json) => ChatTicket(
    id: _int(json['id'] ?? json['ticketId']),
    title: _text(json['title']),
    status: _text(json['status']),
  );
}

/// What the assistant did with a question. Only [answered] has text: the app
/// explains the others itself.
enum ReplyStatus { answered, held, busy, failed }

sealed class ChatEntry {
  const ChatEntry({required this.id, required this.at});

  final String id;
  final DateTime at;

  /// Null for an entry this version of the app does not know.
  static ChatEntry? fromJson(Map<String, dynamic> json) {
    final id = _text(json['id']);
    final at = DateTime.tryParse(_text(json['at'])) ?? DateTime(2000);
    return switch (json['role']) {
      'user' => UserEntry(id: id, at: at, text: _text(json['text'])),
      'assistant' => AssistantEntry(
        id: id,
        at: at,
        messageId: _int(json['messageId']),
        status:
            ReplyStatus.values.asNameMap()[json['status']] ??
            ReplyStatus.failed,
        text: json['text'] is String ? json['text'] as String : null,
        solved: switch (json['feedback']) {
          'solved' => true,
          'unsolved' => false,
          _ => null,
        },
        ticketOffered: json['ticketOffered'] == true,
        supportForwarded: json['supportForwarded'] == true,
      ),
      'support' => StaffEntry(id: id, at: at, text: _text(json['text'])),
      'ticket' => TicketEntry(
        id: id,
        at: at,
        ticket: ChatTicket.fromJson(json),
      ),
      _ => null,
    };
  }
}

class UserEntry extends ChatEntry {
  const UserEntry({required super.id, required super.at, required this.text});

  final String text;
}

class AssistantEntry extends ChatEntry {
  const AssistantEntry({
    required super.id,
    required super.at,
    required this.messageId,
    required this.status,
    required this.text,
    required this.solved,
    required this.ticketOffered,
    this.supportForwarded = false,
  });

  final int messageId;
  final ReplyStatus status;
  final String? text;

  /// The user's answer to "Did this solve it?", if they gave one.
  final bool? solved;

  /// The assistant thinks the team has to act: the ticket button stands out.
  final bool ticketOffered;

  /// The support team has this question and can reply in the app.
  final bool supportForwarded;
}

/// A message from the support team on a ticket opened from the chat.
class StaffEntry extends ChatEntry {
  const StaffEntry({required super.id, required super.at, required this.text});

  final String text;
}

/// A ticket was opened from the chat.
class TicketEntry extends ChatEntry {
  const TicketEntry({
    required super.id,
    required super.at,
    required this.ticket,
  });

  final ChatTicket ticket;
}

String _text(Object? value) => value is String ? value : '';

int _int(Object? value) => value is int ? value : int.tryParse('$value') ?? 0;
