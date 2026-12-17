import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/assistant_layer_harness.dart';

// For now the assistant's button stays off the standby screen.

/// Lets the hint's timers run out.
Future<void> _wait(WidgetTester tester, Duration time) async {
  await tester.pump(time);
  await tester.pumpAndSettle();
}

void main() {
  setUp(AssistantLayer.debugReset);

  testWidgets('no button on standby, but Support still opens the chat; the '
      'button comes back on connecting', (tester) async {
    SharedPreferences.setMockInitialValues({AssistantSeen.key: true});
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
      status: ConnectionStatus.disconnected,
    );
    expect(assistantButton, findsNothing);

    // The quick menu's Support.
    container.read(assistantOpenProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(assistantPanel, findsOneWidget);

    await tester.tapAt(const Offset(40, 80));
    await tester.pumpAndSettle();
    expect(assistantPanel, findsNothing);
    expect(assistantButton, findsNothing);

    setConnectionStatus(container, ConnectionStatus.loading);
    await tester.pumpAndSettle();
    expect(assistantButton, findsOneWidget);

    setConnectionStatus(container, ConnectionStatus.disconnected);
    await tester.pumpAndSettle();
    expect(assistantButton, findsNothing);
  });

  testWidgets('the first-run hint waits for the button and goes with it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final container = await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
      status: ConnectionStatus.disconnected,
    );
    await _wait(tester, const Duration(seconds: 5));
    expect(assistantHint, findsNothing);

    setConnectionStatus(container, ConnectionStatus.loading);
    await _wait(tester, const Duration(milliseconds: 1500));
    expect(assistantHint, findsOneWidget);

    setConnectionStatus(container, ConnectionStatus.disconnected);
    await tester.pumpAndSettle();
    expect(assistantHint, findsNothing);
    expect(assistantButton, findsNothing);
  });
}
