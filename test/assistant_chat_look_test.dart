// How the Defyx Assistant's chat card looks: the robot, the direction of
// each message, and a card that covers the tips card under it.

import 'package:defyx_vpn/features/support/presentation/widgets/chat_text_direction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

/// The Defyx robot, as on the tips card.
final _robot = find.byWidgetPredicate(
  (widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/icons/messages.png',
);

void main() {
  test('a message runs in the direction of its own words', () {
    expect(chatTextDirection('We refunded it.'), TextDirection.ltr);
    expect(chatTextDirection('پرداختم انجام نشد'), TextDirection.rtl);
  });

  testWidgets('the assistant has the Defyx robot beside its messages', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(
        chatOf([question(1, 'VPN?'), reply(1, text: 'Tap connect.')]),
      ),
    );

    // The greeting and the answer.
    expect(_robot, findsNWidgets(2));
  });

  testWidgets('an English message in the Persian app reads left to right, '
      'a Persian one in the English app right to left', (tester) async {
    final api = FakeAssistantChatApi(
      chatOf([question(1, 'Payment failed'), question(2, 'اینترنتم کنده')]),
    );
    await pumpAssistantPanel(tester, api: api, locale: const Locale('fa'));
    expect(
      tester.widget<Text>(find.text('Payment failed')).textDirection,
      TextDirection.ltr,
    );

    await pumpAssistantPanel(tester, api: api);
    expect(
      tester.widget<Text>(find.text('اینترنتم کنده')).textDirection,
      TextDirection.rtl,
    );
  });

  testWidgets('the conversation can not be selected or copied', (tester) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(
        chatOf([question(1, 'VPN?'), reply(1, text: 'Tap connect.')]),
      ),
    );

    expect(find.byType(SelectableText), findsNothing);
    expect(find.byType(SelectionArea), findsNothing);
    await tester.longPress(find.text('Tap connect.'));
    await tester.pumpAndSettle();
    expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
  });

  testWidgets('a notice alone still makes a card that covers the tips card', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(chatOf([], enabled: false)),
    );

    expect(find.text('Open the ticket form'), findsOneWidget);
    final card = tester.getSize(find.byKey(const ValueKey('assistant-panel')));
    expect(card.height, greaterThanOrEqualTo(200));
  });
}
