import 'dart:async';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/domain/assistant_preferences.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_line.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';

// Shared by the Defyx Assistant chat tests.

final at = DateTime.utc(2026, 12, 17, 12);

AssistantChat chatOf(
  List<ChatEntry> messages, {
  bool waiting = false,
  ChatTicket? ticket,
  bool enabled = true,
  ChatLine? line,
}) => AssistantChat(
  enabled: enabled,
  waiting: waiting,
  ticket: ticket,
  messages: messages,
  line: line,
);

UserEntry question(int id, String text) =>
    UserEntry(id: 'q$id', at: at, text: text);

AssistantEntry reply(
  int id, {
  String? text = 'Restart the app.',
  ReplyStatus status = ReplyStatus.answered,
  bool? solved,
}) => AssistantEntry(
  id: 'a$id',
  at: at,
  messageId: id,
  status: status,
  text: text,
  solved: solved,
  ticketOffered: false,
);

/// A backend that answers from [chat] and records what it was asked.
class FakeAssistantChatApi implements AssistantChatApi {
  FakeAssistantChatApi(this.chat);

  AssistantChat chat;
  final sent = <String>[];
  final requestIds = <String>[];
  final tickets = <int?>[];

  /// What each send carried, and the logs each ticket got.
  final preferences = <AssistantPreferences>[];
  final forms = <ChatForm?>[];
  final ticketLogs = <String?>[];

  /// The app settings each ticket got.
  final ticketSettings = <String?>[];

  /// Whether each ticket was to follow the support form's turns.
  final ticketWaits = <bool>[];
  final solved = <int>[];
  int loads = 0;

  /// What the chat becomes once a message is sent.
  AssistantChat Function(String message)? afterSend;
  AssistantChat Function(int? messageId)? afterTicket;
  ApiException? sendError;

  /// Set: opening a ticket fails with it.
  ApiException? ticketError;

  /// Set: loading fails with it.
  ApiException? loadError;

  /// Set: loading waits for it.
  Completer<void>? loadGate;

  @override
  Future<AssistantChat> load() async {
    loads += 1;
    await loadGate?.future;
    if (loadError != null) throw loadError!;
    return chat;
  }

  @override
  Future<AssistantChat> send(
    String requestId,
    String message, {
    AssistantPreferences preferences = const AssistantPreferences(),
    ChatForm? form,
  }) async {
    if (sendError != null) throw sendError!;
    this.preferences.add(preferences);
    requestIds.add(requestId);
    forms.add(form);
    sent.add(message);
    chat = afterSend?.call(message) ?? chat;
    return chat;
  }

  @override
  Future<AssistantChat> feedback(int messageId, {required bool solved}) async {
    if (solved) this.solved.add(messageId);
    return chat;
  }

  @override
  Future<AssistantChat> openTicket(
    int? messageId, {
    String? logs,
    String? settings,
    bool waits = false,
  }) async {
    ticketLogs.add(logs);
    ticketSettings.add(settings);
    ticketWaits.add(waits);
    if (ticketError != null) throw ticketError!;
    tickets.add(messageId);
    chat = afterTicket?.call(messageId) ?? chat;
    return chat;
  }
}
