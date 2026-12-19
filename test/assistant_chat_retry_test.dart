import 'dart:async';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

const _failed = "The chat couldn't start. Check your connection and try again.";
const _preparing = 'Getting the chat ready…';

void main() {
  testWidgets('"Try again" shows the chat getting ready, then the chat', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]))
      ..loadError = const ApiException('', statusCode: 502);
    await pumpAssistantPanel(tester, api: api);
    await tester.pumpAndSettle();
    expect(find.text(_failed), findsOneWidget);

    final gate = Completer<void>();
    api
      ..loadError = null
      ..loadGate = gate;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(_preparing), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(api.loads, 2);
    expect(find.text(assistantGreeting), findsOneWidget);
  });

  testWidgets('a retry that fails again shows the notice again', (
    tester,
  ) async {
    final api = FakeAssistantChatApi(chatOf([]))
      ..loadError = const ApiException('');
    await pumpAssistantPanel(tester, api: api);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(api.loads, 2);
    expect(find.text(_failed), findsOneWidget);
  });
}
