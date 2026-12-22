import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_entry_view.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

// Everyone may ask the assistant; tickets are for Premium users, and
// everyone else is offered Premium instead.

final _openTicket = find.byKey(const ValueKey('chat-open-ticket'));
final _getPremium = find.byKey(const ValueKey('chat-get-premium'));
const _aiNotice =
    "AI answers can be wrong; we can't take responsibility for them, and our "
    "team may read your chat. Don't send passwords or config links. We "
    'remove personal details, anonymize chats for training and delete them '
    'after 90 days.';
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
      "Lots of people are asking right now. Try again in a minute. Premium "
      "users' questions are answered first.",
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
    // Behind "More details", so it doesn't crowd the chat.
    expect(find.text(_aiNotice), findsNothing);
    await tester.tap(find.byKey(const ValueKey('chat-more-details')));
    await tester.pumpAndSettle();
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
    await confirmTicket(tester);
    expect(api.tickets, [null]);
  });

  testWidgets('a ticket is not opened when its dialog is cancelled', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(
      chatOf([question(1, 'VPN?'), reply(1, solved: true)]),
    );
    await pumpAssistantPanel(tester, api: api);
    await tester.tap(_openTicket);
    await tester.pumpAndSettle();
    expect(find.text('Open a ticket?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.tickets, isEmpty);
  });

  for (final (what, messages, offersPremium) in [
    ('an empty chat', <ChatEntry>[], false),
    (
      'an answered chat',
      [question(1, 'VPN?'), reply(1, text: 'Tap connect.')],
      true,
    ),
    (
      'a held reply',
      [question(1, 'Refund?'), reply(1, status: ReplyStatus.held, text: null)],
      true,
    ),
  ]) {
    testWidgets('without Premium, $what is open to chat but offers no '
        'ticket', (tester) async {
      await pumpAssistantPanel(
        tester,
        premium: false,
        api: FakeAssistantChatApi(chatOf(messages)),
      );
      expect(find.byKey(const ValueKey('chat-input')), findsOneWidget);
      expect(find.text('EXAMPLE'), findsNothing);
      expect(_openTicket, findsNothing);
      expect(_getPremium, offersPremium ? findsOneWidget : findsNothing);
      if (!offersPremium) return;

      await tester.tap(_getPremium);
      await tester.pumpAndSettle();
      expect(find.text('Premium screen'), findsOneWidget);
    });
  }

  testWidgets('without Premium, a question goes to the assistant', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    await pumpAssistantPanel(tester, premium: false, api: api);
    await tester.enterText(find.byKey(const ValueKey('chat-input')), 'VPN?');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pump();
    expect(api.sent, ['VPN?']);
  });
}
