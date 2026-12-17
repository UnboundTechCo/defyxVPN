import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

void main() {
  testWidgets('a ready-made question is sent as the user\'s message', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    api.afterSend = (text) => chatOf([question(1, text)], waiting: true);
    await pumpAssistantPanel(tester, api: api);

    expect(find.text("XRAY ISN'T WORKING FOR ME"), findsOneWidget);
    await tester.tap(find.text("XRAY ISN'T WORKING FOR ME"));
    await tester.pump();

    expect(api.sent, ["Xray isn't working for me"]);
    expect(find.text("Xray isn't working for me"), findsOneWidget);
    // Not while the assistant answers.
    final chip = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text("XRAY ISN'T WORKING FOR ME"),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(chip.onPressed, isNull);
  });

  testWidgets('ready-made questions step aside for "Solved / Not solved"', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(
      chatOf([question(1, 'Slow?'), reply(1, text: 'Try Fastlane.')]),
    );
    await pumpAssistantPanel(tester, api: api);

    expect(find.text('SOLVED'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-presets')), findsNothing);

    api.chat = chatOf([
      question(1, 'Slow?'),
      reply(1, text: 'Try Fastlane.', solved: true),
    ]);
    await tester.tap(find.text('SOLVED'));
    await tester.pump();
    expect(api.solved, [1]);
    expect(find.text('Glad it helped!'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-presets')), findsOneWidget);
  });
}
