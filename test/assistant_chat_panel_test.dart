import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

void main() {
  testWidgets('asks, waits for the answer, then opens a ticket', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    api.afterSend = (text) => chatOf([question(1, text)], waiting: true);
    await pumpAssistantPanel(tester, api: api);

    expect(find.text('DEFYX'), findsOneWidget);
    expect(find.text(assistantGreeting), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('chat-input')), 'VPN?');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pump();
    expect(api.sent, ['VPN?']);
    expect(find.text('VPN?'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-typing')), findsOneWidget);

    // The answer arrives with the next poll.
    api.chat = chatOf([question(1, 'VPN?'), reply(1, text: 'Tap connect.')]);
    await tester.pump(answerPoll);
    await tester.pump();
    expect(find.byKey(const ValueKey('chat-typing')), findsNothing);
    expect(find.text('Tap connect.'), findsOneWidget);
    expect(find.text('SOLVED'), findsOneWidget);
    // The greeting stays at the top.
    expect(find.text(assistantGreeting), findsOneWidget);

    api.afterTicket = (_) => chatOf([
      question(1, 'VPN?'),
      reply(1, text: 'Tap connect.', solved: false),
      TicketEntry(
        id: 't9',
        at: at,
        ticket: const ChatTicket(id: 9, title: 'VPN?', status: 'in_progress'),
      ),
    ], ticket: const ChatTicket(id: 9, title: 'VPN?', status: 'in_progress'));
    await tester.tap(find.text('NOT SOLVED, OPEN A TICKET'));
    await confirmTicket(tester);
    expect(api.tickets, [1]);
    expect(api.ticketLogs, [null]);
    expect(find.text('Ticket #9 opened: VPN?'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-ticket-banner')), findsOneWidget);
    expect(find.text('SOLVED'), findsNothing);
  });

  testWidgets('a reply held for a person offers a ticket, not "Solved"', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(
      chatOf([
        question(1, 'Refund?'),
        reply(1, text: null, status: ReplyStatus.held),
      ]),
    );
    await pumpAssistantPanel(tester, api: api);

    expect(
      find.text(
        "This needs a person from our team. Open a ticket and they'll answer you here.",
      ),
      findsOneWidget,
    );
    expect(find.text('SOLVED'), findsNothing);
    expect(find.text('OPEN A TICKET'), findsOneWidget);
  });

  testWidgets('a switched-off chat points to the ticket form', (tester) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(AssistantChat.off),
    );

    expect(find.text('Open the ticket form'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-input')), findsNothing);
  });

  testWidgets('a forwarded question gets a staff reply in the app', (
    tester,
  ) async {
    final message = question(1, 'VPN?');
    final forwarded = ChatEntry.fromJson({
      'id': 'a1',
      'at': at.toIso8601String(),
      'role': 'assistant',
      'messageId': 1,
      'status': 'held',
      'supportForwarded': true,
    })!;
    final api = FakeAssistantChatApi(chatOf([message, forwarded]));
    await pumpAssistantPanel(tester, api: api, premium: false);

    expect(
      find.text(
        'We sent your message to support. Check back here for a reply. It may take some time.',
      ),
      findsOneWidget,
    );
    expect(find.text('Get Premium'), findsNothing);
    expect(find.byKey(const ValueKey('chat-typing')), findsNothing);

    api.chat = chatOf([
      message,
      forwarded,
      StaffEntry(id: 's1', at: at, text: 'Try updating your configs.'),
    ]);
    await tester.pump(idlePoll);
    await tester.pump();
    expect(find.text('Try updating your configs.'), findsOneWidget);
  });

  testWidgets('signed out: signs in the guest, and offers a retry', (
    tester,
  ) async {
    var attempts = 0;
    await pumpAssistantPanel(
      tester,
      api: null,
      loggedIn: false,
      signInGuest: (_) async {
        attempts += 1;
        return false;
      },
    );
    await tester.pump();

    expect(attempts, 1);
    expect(
      find.text(
        "The chat couldn't start. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(attempts, 2);
  });
}
