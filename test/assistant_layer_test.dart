import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/assistant_layer_harness.dart';

void main() {
  setUp(() {
    AssistantLayer.debugReset();
    SharedPreferences.setMockInitialValues({AssistantSeen.key: true});
  });

  testWidgets('the sparkle opens the chat in its place; a tap beside it '
      'closes it', (tester) async {
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
    );

    expect(assistantButton, findsOneWidget);
    expect(assistantPanel, findsNothing);

    await tester.tap(assistantButton);
    await tester.pumpAndSettle();
    expect(container.read(assistantOpenProvider), isTrue);
    expect(assistantPanel, findsOneWidget);
    expect(assistantButton, findsNothing);
    expect(find.text('DEFYX'), findsOneWidget);
    expect(await AssistantSeen.get(), isTrue);

    // Over the button, beside the chat.
    await tester.tapAt(const Offset(40, 80));
    await tester.pumpAndSettle();
    expect(container.read(assistantOpenProvider), isFalse);
    expect(assistantPanel, findsNothing);
    expect(assistantButton, findsOneWidget);
  });

  testWidgets('the chevron pinned at the top start of the chat closes it', (
    tester,
  ) async {
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
    );
    await tester.tap(assistantButton);
    await tester.pumpAndSettle();

    final close = find.byKey(const ValueKey('assistant-close'));
    expect(close, findsOneWidget);
    // Inside the card, at its top start corner (left in English).
    final panel = tester.getRect(assistantPanel);
    final chevron = tester.getRect(close);
    expect(chevron.top, greaterThanOrEqualTo(panel.top));
    expect(chevron.top - panel.top, lessThan(20));
    expect(chevron.left, greaterThanOrEqualTo(panel.left));
    expect(chevron.left - panel.left, lessThan(20));

    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(container.read(assistantOpenProvider), isFalse);
    expect(assistantPanel, findsNothing);
    expect(assistantButton, findsOneWidget);
  });

  testWidgets('the button shows in every connection state', (tester) async {
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
    );
    for (final status in ConnectionStatus.values) {
      setConnectionStatus(container, status);
      await tester.pumpAndSettle();
      expect(assistantButton, findsOneWidget, reason: status.name);
    }
  });

  testWidgets('a failed connection offers help; the hint opens the chat', (
    tester,
  ) async {
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
    );

    setConnectionStatus(container, ConnectionStatus.error);
    await tester.pumpAndSettle();
    expect(assistantHint, findsOneWidget);

    await tester.tap(assistantHint);
    await tester.pumpAndSettle();
    expect(assistantPanel, findsOneWidget);
    expect(assistantHint, findsNothing);

    // Closed, the chat stops asking the server for news.
    container.read(assistantOpenProvider.notifier).state = false;
    await tester.pumpAndSettle();
  });

  testWidgets('only on the home screen; leaving it closes the chat', (
    tester,
  ) async {
    final home = ValueNotifier(true);
    final container = await pumpAssistantLayer(tester, home: home);
    await tester.tap(assistantButton);
    await tester.pumpAndSettle();
    expect(assistantPanel, findsOneWidget);

    home.value = false;
    await tester.pumpAndSettle();
    expect(assistantPanel, findsNothing);
    expect(assistantButton, findsNothing);
    expect(container.read(assistantOpenProvider), isFalse);

    home.value = true;
    await tester.pumpAndSettle();
    expect(assistantButton, findsOneWidget);
    expect(assistantPanel, findsNothing);
  });

  testWidgets('the button makes room for an ad and comes back after it', (
    tester,
  ) async {
    final ad = ValueNotifier(true);
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
      ad: ad,
    );
    await tester.pumpAndSettle();
    expect(assistantButton, findsNothing);

    ad.value = false;
    await tester.pumpAndSettle();
    expect(assistantButton, findsOneWidget);

    // A chat already open stays when an ad comes.
    container.read(assistantOpenProvider.notifier).state = true;
    await tester.pumpAndSettle();
    ad.value = true;
    await tester.pumpAndSettle();
    expect(assistantPanel, findsOneWidget);

    container.read(assistantOpenProvider.notifier).state = false;
    await tester.pumpAndSettle();
    expect(assistantButton, findsNothing);
  });
}
