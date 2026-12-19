import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

const _form = 'Open the ticket form';
const _offFree =
    "The chat isn't available right now. Try again later. "
    'With Premium, you can write to us with the ticket form.';

// Like tickets in the chat, the website's ticket form is for Premium users.
void main() {
  testWidgets('a switched-off chat offers Premium, not the form', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(AssistantChat.off),
      premium: false,
    );

    expect(find.text(_offFree), findsOneWidget);
    expect(find.text(_form), findsNothing);
    await tester.tap(find.text('Get Premium'));
    await tester.pumpAndSettle();
    expect(find.text('Premium screen'), findsOneWidget);
  });

  for (final premium in [true, false]) {
    final who = premium ? 'Premium users' : 'others';
    testWidgets('a chat that could not start: what $who are offered', (
      tester,
    ) async {
      final api = FakeAssistantChatApi(chatOf([]))
        ..loadError = const ApiException('');
      await pumpAssistantPanel(tester, api: api, premium: premium);
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text(_form), premium ? findsOneWidget : findsNothing);
      expect(find.text('Get Premium'), findsNothing);
    });
  }

  testWidgets('a ticket refused for no Premium says tickets are for Premium', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([question(1, 'VPN?'), reply(1)]))
      ..ticketError = const ApiException('', statusCode: 403);
    await pumpAssistantPanel(tester, api: api);

    await tester.tap(find.text('NOT SOLVED, OPEN A TICKET'));
    await confirmTicket(tester);
    // The request, then the toast's entrance.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(api.tickets, isEmpty);
    expect(find.text('Tickets are for Premium users.'), findsOneWidget);
    expect(find.text("Your message wasn't sent. Try again."), findsNothing);
    // The toast closes by itself.
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });
}
