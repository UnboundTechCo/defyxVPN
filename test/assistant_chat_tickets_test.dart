import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

// Tickets are for Premium users; everyone else is offered Premium instead.

final _openTicket = find.byKey(const ValueKey('chat-open-ticket'));
final _getPremium = find.byKey(const ValueKey('chat-get-premium'));
const _aiNotice =
    "Answers are written by AI and can be wrong. We can't take "
    'responsibility for them. We may send your question to our support team.';

void main() {
  test('only Premium users are told to open a ticket', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    for (final status in ReplyStatus.values) {
      expect(replyNote(l10n, status, tickets: true), contains('ticket'));
      expect(
        replyNote(l10n, status, tickets: false),
        isNot(contains('or open a ticket')),
      );
    }
    expect(
      replyNote(l10n, ReplyStatus.busy, tickets: false),
      "I'm busy right now. Try again in a minute.",
    );
  });

  test('a donated (gift) Premium plan opens no tickets, as on the server', () {
    SettingsItem method({bool premium = true, String? kind}) => SettingsItem(
      id: 'm',
      title: 'Method',
      isEnabled: true,
      isAccessible: true,
      isPremium: premium,
      kind: kind,
    );
    expect(supportPremiumOf([method(kind: 'premium')]), isTrue);
    // Older flowlines send no kind.
    expect(supportPremiumOf([method()]), isTrue);
    expect(supportPremiumOf([method(kind: 'gift')]), isFalse);
    expect(supportPremiumOf([method(premium: false, kind: 'market')]), isFalse);
    expect(supportPremiumOf(const []), isFalse);
  });

  testWidgets('the chat discloses AI answers and possible handoff', (
    tester,
  ) async {
    await pumpAssistantPanel(tester, api: FakeAssistantChatApi(chatOf([])));
    expect(find.text(_aiNotice), findsOneWidget);
  });

  testWidgets('no ticket chip before the first question', (tester) async {
    await pumpAssistantPanel(tester, api: FakeAssistantChatApi(chatOf([])));
    expect(_openTicket, findsNothing);
    expect(_getPremium, findsNothing);
  });

  testWidgets('with Premium, "Open a ticket" opens one about the latest '
      'question', (tester) async {
    final api = FakeAssistantChatApi(
      chatOf([question(1, 'VPN?'), reply(1, solved: true)]),
    );
    await pumpAssistantPanel(tester, api: api);
    expect(find.text('Glad it helped!'), findsOneWidget);

    await tester.tap(_openTicket);
    await tester.pump();
    expect(api.tickets, [null]);
  });

  testWidgets('without Premium, a held reply offers Premium, not a ticket', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      premium: false,
      api: FakeAssistantChatApi(
        chatOf([
          question(1, 'Refund?'),
          reply(1, status: ReplyStatus.held, text: null),
        ]),
      ),
    );
    expect(
      find.text(
        'This needs a person from our team. With Premium, you can open a '
        "ticket and they'll answer you here.",
      ),
      findsOneWidget,
    );
    expect(_openTicket, findsNothing);

    await tester.tap(find.text('GET PREMIUM'));
    await tester.pumpAndSettle();
    expect(find.text('Premium screen'), findsOneWidget);
  });

  testWidgets('without Premium, an answer offers "Solved" or Premium', (
    tester,
  ) async {
    await pumpAssistantPanel(
      tester,
      premium: false,
      api: FakeAssistantChatApi(
        chatOf([question(1, 'VPN?'), reply(1, text: 'Tap connect.')]),
      ),
    );
    expect(find.text('SOLVED'), findsOneWidget);
    expect(find.text('NOT SOLVED, GET PREMIUM'), findsOneWidget);
    expect(_openTicket, findsNothing);
  });
}
