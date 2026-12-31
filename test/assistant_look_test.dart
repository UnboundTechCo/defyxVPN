// The Defyx Assistant's look: liquid-glass button with its hint beside it,
// and the send button as tall as the text field.

import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/shared/widgets/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/assistant_layer_harness.dart';
import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

void main() {
  setUp(() {
    AssistantLayer.debugReset();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('the button is liquid glass; its hint rests a corner on its '
      'shoulder, clear of the sparkle', (tester) async {
    await pumpAssistantLayer(tester, home: ValueNotifier(true));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: assistantButton,
        matching: find.byType(LiquidGlassCircle),
      ),
      findsOneWidget,
    );
    final hint = tester.getRect(assistantHint);
    final button = tester.getRect(assistantButton);
    expect(hint.bottom, inExclusiveRange(button.top, button.center.dy - 11));
    expect(hint.right, inExclusiveRange(button.left, button.center.dx - 11));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('the send button is as tall as the text field', (tester) async {
    await pumpAssistantPanel(tester, api: FakeAssistantChatApi(chatOf([])));
    final field = tester.getRect(find.byKey(const ValueKey('chat-input')));
    final send = tester.getRect(find.byKey(const ValueKey('chat-send')));
    expect(send.height, closeTo(field.height, 0.5));
    expect(send.center.dy, closeTo(field.center.dy, 0.5));
    // The field draws its border around its content: a minimum height on
    // the decoration would make its box taller than the border it draws.
    final decoration = tester
        .widget<TextField>(find.byKey(const ValueKey('chat-input')))
        .decoration!;
    expect(decoration.constraints, isNull);
  });
}
