import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_chat_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_assistant_chat.dart';

class _FakeAuth extends AuthNotifier {
  _FakeAuth(this.loggedIn);

  final bool loggedIn;

  @override
  Future<AuthData> build() async => AuthData(email: '', isLoggedIn: loggedIn);
}

const _greeting =
    "You can describe the issue you're experiencing so we can guide you, or "
    'select one of the predefined options.';

Future<void> _pump(
  WidgetTester tester, {
  required AssistantChatApi? api,
  bool loggedIn = true,
  GuestSignIn? signInGuest,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith(() => _FakeAuth(loggedIn)),
        assistantChatApiProvider.overrideWith((ref) async => api),
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            backgroundColor: Colors.indigo,
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 600),
                child: AssistantChatPanel(
                  signInGuest: signInGuest ?? (_) async => true,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('asks, waits for the answer, then opens a ticket', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    api.afterSend = (text) => chatOf([question(1, text)], waiting: true);
    await _pump(tester, api: api);

    expect(find.text('DEFYX'), findsOneWidget);
    expect(find.text(_greeting), findsOneWidget);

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
    expect(find.text(_greeting), findsOneWidget);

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
    await tester.pump();
    expect(api.tickets, [1]);
    expect(find.text('Ticket #9 opened: VPN?'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-ticket-banner')), findsOneWidget);
    expect(find.text('SOLVED'), findsNothing);
  });

  testWidgets('a ready-made question is sent as the user\'s message', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]));
    api.afterSend = (text) => chatOf([question(1, text)], waiting: true);
    await _pump(tester, api: api);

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
    await _pump(tester, api: api);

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

  testWidgets('a reply held for a person offers a ticket, not "Solved"', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(
      chatOf([
        question(1, 'Refund?'),
        reply(1, text: null, status: ReplyStatus.held),
      ]),
    );
    await _pump(tester, api: api);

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
    await _pump(tester, api: FakeAssistantChatApi(AssistantChat.off));

    expect(find.text('Open the ticket form'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-input')), findsNothing);
  });

  testWidgets('signed out: signs in the guest, and offers a retry', (
    tester,
  ) async {
    var attempts = 0;
    await _pump(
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
