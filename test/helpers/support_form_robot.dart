import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// How the support form tests find and press things.

final messageField = find.byKey(const ValueKey('chat-message'));

Finder picked(String field) => find.byKey(ValueKey('chat-picked-$field'));

/// Presses [key], scrolled into view first. [settle]: not while the chat
/// waits for an answer, which it asks for again and again.
Future<void> tapKey(
  WidgetTester tester,
  String key, {
  bool settle = true,
}) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  settle ? await tester.pumpAndSettle() : await tester.pump();
  await tester.pump();
}

/// The step that is lit under the chat: write, send or wait.
void expectStep(WidgetTester tester, String step) =>
    expect(tester.widget<ChatSteps>(find.byType(ChatSteps)).current.name, step);

/// A question and an answer from just now: a day later the chat offers a new
/// question instead.
UserEntry fresh(int id, String text) =>
    UserEntry(id: 'q$id', at: DateTime.now(), text: text);

AssistantEntry answer(int id, {bool? solved}) => AssistantEntry(
  id: 'a$id',
  at: DateTime.now(),
  messageId: id,
  status: ReplyStatus.answered,
  text: 'Restart the app.',
  solved: solved,
  ticketOffered: false,
);
