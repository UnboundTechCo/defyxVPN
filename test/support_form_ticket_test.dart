import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';
import 'helpers/fake_support_desk.dart';
import 'helpers/support_form_robot.dart';

// A ticket in the chat with the support form: sent as it was written, then
// the person waits. "I forgot something" once, one reply per answer.

final _forgot = find.byKey(const ValueKey('chat-forgot'));

AssistantChat _withTicket({
  bool canAddDetails = false,
  bool canReply = false,
}) => chatOf(
  [fresh(1, 'VPN?'), answer(1)],
  ticket: ChatTicket(
    id: 40,
    title: 'VPN?',
    status: canReply ? 'answered' : 'in_progress',
    waits: true,
    canAddDetails: canAddDetails,
    canReply: canReply,
  ),
);

void main() {
  testWidgets('not solved: the question becomes a ticket as it is', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([fresh(1, 'VPN?'), answer(1)]))
      ..afterTicket = (_) => _withTicket(canAddDetails: true);
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());
    await tester.tap(find.text('NOT SOLVED, OPEN A TICKET'));
    await tester.pumpAndSettle();
    expect(find.textContaining('as you wrote it'), findsOneWidget);
    await tester.tap(find.text('Send ticket'));
    await tester.pumpAndSettle();

    expect(api.tickets, [1]);
    expect(api.ticketWaits, [true]);
    expectStep(tester, 'wait');
    expect(find.textContaining('Ticket #40 is with support.'), findsOneWidget);
    expect(find.text("Wait for support's answer"), findsOneWidget);
    expect(messageField, findsNothing);
  });

  testWidgets('"I forgot something" adds one message, once', (tester) async {
    final api = FakeAssistantChatApi(_withTicket(canAddDetails: true))
      ..afterSend = (_) => _withTicket();
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());
    expect(messageField, findsNothing);
    await tapKey(tester, 'chat-forgot');
    expect(find.textContaining('You can do this once.'), findsOneWidget);
    await tester.enterText(messageField, 'Android 14');
    await tester.pumpAndSettle();
    await tapKey(tester, 'chat-message-send');

    expect(api.sent, ['Android 14']);
    expect(_forgot, findsNothing);
    expect(messageField, findsNothing);
    expectStep(tester, 'wait');
  });

  testWidgets('support answered: one reply, then waiting again', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(_withTicket(canReply: true))
      ..afterSend = (_) => _withTicket(canAddDetails: true);
    await pumpAssistantPanel(tester, api: api, desk: FakeSupportDeskApi());
    expect(find.text('Support answered ticket #40.'), findsOneWidget);
    expectStep(tester, 'write');
    await tester.enterText(messageField, 'Still the same');
    await tester.pumpAndSettle();
    await tapKey(tester, 'chat-message-send');
    expect(api.sent, ['Still the same']);
    expect(messageField, findsNothing);
    expect(_forgot, findsOneWidget);
  });

  testWidgets('"Solved" closes the ticket', (tester) async {
    final api = FakeAssistantChatApi(_withTicket(canReply: true));
    final desk = FakeSupportDeskApi();
    await pumpAssistantPanel(tester, api: api, desk: desk);
    api.chat = chatOf([fresh(1, 'VPN?'), answer(1, solved: true)]);
    await tapKey(tester, 'chat-ticket-solved');
    expect(desk.closed, [40]);
    expect(find.byKey(const ValueKey('chat-new-question')), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('a ticket from the website shows here, and is written on there', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    final desk = FakeSupportDeskApi(deskJson(ticket: webTicket(answered: true)))
      ..after = deskJson(ticket: webTicket());
    await pumpAssistantPanel(tester, api: api, desk: desk);
    expect(find.text('I paid but got no receipt'), findsOneWidget);
    expect(find.text('Here it is.'), findsOneWidget);
    await tester.enterText(messageField, 'It has the wrong name');
    await tester.pumpAndSettle();
    await tapKey(tester, 'chat-message-send');

    expect(desk.written, [(71, 'It has the wrong name')]);
    expect(api.sent, isEmpty);
    expectStep(tester, 'wait');
  });

  testWidgets('a ticket is open elsewhere: says so and shows it', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([fresh(1, 'VPN?'), answer(1)]))
      ..ticketError = const ApiException(
        '',
        statusCode: 409,
        code: 'TICKET_OPEN',
      );
    final desk = FakeSupportDeskApi();
    await pumpAssistantPanel(tester, api: api, desk: desk);
    desk.after = null;
    desk.desk = FakeSupportDeskApi(deskJson(ticket: webTicket())).desk;
    await tester.tap(find.text('NOT SOLVED, OPEN A TICKET'));
    await confirmTicket(tester);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.textContaining("This wasn't sent."), findsOneWidget);
    expect(find.textContaining('Ticket #71 is with support.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('reads right to left in Persian, with Persian labels', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(chatOf([])),
      desk: FakeSupportDeskApi(),
      locale: const Locale('fa'),
    );
    expect(find.text('موضوع چیه؟'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
    double x(String step) =>
        tester.getCenter(find.byKey(ValueKey('chat-step-$step'))).dx;
    expect(x('write'), greaterThan(x('send')));
    expect(x('send'), greaterThan(x('wait')));
    expect(find.text('۱'), findsOneWidget);
  });
}
