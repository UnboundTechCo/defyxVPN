import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';
import 'helpers/fake_support_desk.dart';
import 'helpers/support_form_robot.dart';

// The support form in the chat: a topic, its quick questions, one message
// with everything, then waiting for the answer without a text field.

const _question = 'Since yesterday it says error 12 and never connects.';

void main() {
  testWidgets('topic, quick questions, one message: all sent at once', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    api.afterSend = (text) => chatOf([fresh(1, text)], waiting: true);
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());

    // Only the topics: no field to write "hi" in.
    expect(find.text('What is it about?'), findsOneWidget);
    expect(messageField, findsNothing);
    expect(find.byKey(const ValueKey('chat-input')), findsNothing);
    expectStep(tester, 'write');

    await tapKey(tester, 'chat-option-connection');
    // This device is picked already.
    expect(picked('device'), findsOneWidget);
    expect(find.text('Android'), findsOneWidget);
    await tapKey(tester, 'chat-option-mci');
    await tapKey(tester, 'chat-option-skip');

    await tester.enterText(messageField, _question);
    await tester.pumpAndSettle();
    expectStep(tester, 'send');
    expect(find.textContaining('Not sent yet.'), findsOneWidget);
    expect(api.sent, isEmpty);

    await tapKey(tester, 'chat-message-send', settle: false);
    expect(api.sent, [_question]);
    expect(api.forms.single?.toJson(), {
      'topic': 'connection',
      'details': {'device': 'android', 'network': 'mci'},
    });
    // The answer is on its way: nothing to write in.
    expectStep(tester, 'wait');
    expect(messageField, findsNothing);
    expect(find.textContaining('Your question is sent.'), findsOneWidget);
  });

  testWidgets('a few characters are not sent', (tester) async {
    final api = FakeAssistantChatApi(chatOf([]));
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());
    await tapKey(tester, 'chat-option-other');
    await tester.enterText(messageField, 'hello');
    await tester.pumpAndSettle();
    expectStep(tester, 'write');
    await tapKey(tester, 'chat-message-send');
    expect(api.sent, isEmpty);
    expect(find.textContaining('Write a little more'), findsOneWidget);
  });

  testWidgets('a pick can be taken back, and another topic starts over', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(chatOf([])),
      desk: FakeSupportDeskApi(),
    );
    await tapKey(tester, 'chat-option-connection');
    await tapKey(tester, 'chat-picked-device');
    expect(find.text('Your device?'), findsOneWidget);
    await tapKey(tester, 'chat-option-ios');
    expect(find.text('Internet provider?'), findsOneWidget);
    await tapKey(tester, 'chat-picked-topic');
    expect(find.text('What is it about?'), findsOneWidget);
  });

  testWidgets('what did not go is still there, and goes once', (tester) async {
    final api = FakeAssistantChatApi(chatOf([]))
      ..sendError = const ApiException('');
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());
    await tapKey(tester, 'chat-option-other');
    await tester.enterText(messageField, _question);
    await tester.pumpAndSettle();
    await tapKey(tester, 'chat-message-send');
    expect(find.text(_question), findsOneWidget);
    expect(find.textContaining('Not sent yet.'), findsOneWidget);

    api
      ..sendError = null
      ..afterSend = (text) => chatOf([fresh(1, text), answer(1)]);
    await tapKey(tester, 'chat-message-send');
    expect(api.sent, [_question]);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('an answer takes one more message, "Solved" a new question', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([fresh(1, 'VPN?'), answer(1)]));
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());
    expect(messageField, findsOneWidget);
    expect(find.textContaining('Is something missing?'), findsOneWidget);

    api.chat = chatOf([fresh(1, 'VPN?'), answer(1, solved: true)]);
    await tester.tap(find.text('SOLVED'));
    await tester.pumpAndSettle();
    expect(find.text('Glad it helped!'), findsOneWidget);
    expect(messageField, findsNothing);
    expect(find.byKey(const ValueKey('chat-steps')), findsNothing);

    await tapKey(tester, 'chat-new-question');
    expect(find.text('What is it about?'), findsOneWidget);
  });

  testWidgets('support has the question: no field, only a new question', (
    tester,
  ) async {
    final forwarded = AssistantEntry(
      id: 'a1',
      at: DateTime.now(),
      messageId: 1,
      status: ReplyStatus.held,
      text: null,
      solved: null,
      ticketOffered: false,
      supportForwarded: true,
    );
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(chatOf([fresh(1, 'Refund?'), forwarded])),
      desk: FakeSupportDeskApi(),
    );
    expectStep(tester, 'wait');
    expect(messageField, findsNothing);
    expect(find.byKey(const ValueKey('chat-new-question')), findsOneWidget);
  });

  testWidgets('a server without the form keeps the open chat', (tester) async {
    final desk = FakeSupportDeskApi()
      ..error = const ApiException('', statusCode: 404);
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(chatOf([])),
      desk: desk,
    );
    expect(find.byKey(const ValueKey('chat-input')), findsOneWidget);
    expect(find.text(assistantGreeting), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-steps')), findsNothing);
  });
}
