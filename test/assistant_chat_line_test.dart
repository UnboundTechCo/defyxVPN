import 'package:defyx_vpn/features/support/application/chat_poll.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

// While the question waits in line for the assistant (Premium users first),
// the chat says where it stands instead of showing the typing dots.

const _premiumFirst = "Premium users' questions are answered first.";

AssistantChat _inLine(int position, int etaSeconds) => chatOf(
  [question(1, 'VPN?')],
  waiting: true,
  line: ChatLine(
    position: position,
    eta: Duration(seconds: etaSeconds),
  ),
);

void main() {
  test("reads the server's place in line, and ignores a broken one", () {
    final line = ChatLine.fromJson({'position': 4, 'etaSeconds': 150});
    expect(line?.position, 4);
    expect(line?.minutes, 3);
    expect(ChatLine.fromJson({'position': 2, 'etaSeconds': 5})?.minutes, 1);
    expect(ChatLine.fromJson({'position': 0}), isNull);
    expect(ChatLine.fromJson('soon'), isNull);
    expect(
      AssistantChat.fromJson({
        'enabled': true,
        'waiting': true,
        'line': {'position': 7, 'etaSeconds': 600},
        'messages': [],
      }).line?.position,
      7,
    );
  });

  test('asks less often further back in line', () {
    expect(chatPollAfter(_inLine(10, 300)), linePoll);
    expect(chatPollAfter(_inLine(2, 60)), answerPoll);
    expect(chatPollAfter(chatOf([], waiting: true)), answerPoll);
    expect(chatPollAfter(chatOf([])), idlePoll);
  });

  testWidgets('shows the place in line, and that Premium goes first', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      premium: false,
      api: FakeAssistantChatApi(_inLine(4, 150)),
    );
    expect(find.byKey(const ValueKey('chat-typing')), findsNothing);
    expect(
      find.text(
        "Lots of questions right now. You're number 4 in line, about 3 "
        'minutes to go. You can close the chat: your answer will be here. '
        '$_premiumFirst',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Premium users are not told that Premium goes first', (
    tester,
  ) async {
    await pumpAssistantPanel(tester, api: FakeAssistantChatApi(_inLine(1, 20)));
    expect(
      find.textContaining("You're number 1 in line, about a minute"),
      findsOneWidget,
    );
    expect(find.textContaining(_premiumFirst), findsNothing);
  });

  testWidgets('in Persian, the place in line reads informally', (tester) async {
    await pumpAssistantPanel(
      tester,
      locale: const Locale('fa'),
      api: FakeAssistantChatApi(_inLine(4, 150)),
    );
    expect(find.textContaining('نفر 4 صفی'), findsOneWidget);
  });
}
