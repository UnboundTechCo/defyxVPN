import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/assistant_layer_harness.dart';

const _hintText = 'Do you need any help?';

/// Lets the hint's timers run out.
Future<void> _wait(WidgetTester tester, Duration time) async {
  await tester.pump(time);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    AssistantLayer.debugReset();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('first run: "Do you need any help?" once, until opened', (
    tester,
  ) async {
    final home = ValueNotifier(true);
    await pumpAssistantLayer(tester, home: home);

    expect(assistantHint, findsNothing);
    await _wait(tester, const Duration(milliseconds: 1500));
    expect(find.text(_hintText), findsOneWidget);

    // It goes by itself, and comes back no more this run.
    await _wait(tester, const Duration(seconds: 6));
    expect(assistantHint, findsNothing);
    home.value = false;
    await tester.pump();
    home.value = true;
    await _wait(tester, const Duration(seconds: 2));
    expect(assistantHint, findsNothing);
  });

  testWidgets('no first-run hint once the chat was opened before', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({AssistantSeen.key: true});
    await pumpAssistantLayer(tester, home: ValueNotifier(true));
    await _wait(tester, const Duration(seconds: 2));
    expect(assistantHint, findsNothing);
  });

  testWidgets('no first-run hint over an ad', (tester) async {
    await pumpAssistantLayer(
      tester,
      home: ValueNotifier(true),
      ad: ValueNotifier(true),
    );
    await _wait(tester, const Duration(seconds: 2));
    expect(assistantHint, findsNothing);
  });

  testWidgets('the first-run hint waits for a dialog over home, such as the '
      'privacy notice', (tester) async {
    await pumpAssistantLayer(tester, home: ValueNotifier(true));
    final context = tester.element(find.byType(AssistantLayer));
    showDialog<void>(
      context: context,
      builder: (_) => const Center(child: Text('Privacy Notice')),
    );
    await tester.pumpAndSettle();

    await _wait(tester, const Duration(seconds: 5));
    expect(assistantHint, findsNothing);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await _wait(tester, const Duration(milliseconds: 1500));
    expect(find.text(_hintText), findsOneWidget);

    await _wait(tester, const Duration(seconds: 6));
    expect(assistantHint, findsNothing);
  });
}
