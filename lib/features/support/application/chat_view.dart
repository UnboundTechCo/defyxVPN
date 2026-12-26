import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:flutter/foundation.dart';

/// The chat on screen, and the messages still on their way to the server.
@immutable
class ChatView {
  const ChatView({
    required this.chat,
    this.outbox = const [],
    this.acting = false,
  });

  final AssistantChat chat;

  /// Sent, not yet stored: shown as the user's messages, greyed.
  final List<String> outbox;

  /// A button's request (feedback, ticket) is under way.
  final bool acting;

  /// Whether a new message may go now: not while the assistant answers.
  bool get canSend => !chat.waiting && outbox.isEmpty;

  ChatView copyWith({
    AssistantChat? chat,
    List<String>? outbox,
    bool? acting,
  }) => ChatView(
    chat: chat ?? this.chat,
    outbox: outbox ?? this.outbox,
    acting: acting ?? this.acting,
  );
}
