// The Defyx Assistant's look: liquid-glass button with its hint beside it,
// the send button as tall as the text field, and its switches in Settings
// mirrored in Persian.

import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_assistant_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  testWidgets('in Persian all of the dialog\'s switch rows are mirrored', (
    tester,
  ) async {
    await _pumpSettingsRows(tester, const Locale('fa'));
    Rect toggleOf(String key) => tester.getRect(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(DefyxSwitch),
      ),
    );
    expect(toggleOf('settings-share-details').center.dx, lessThan(100));
    expect(toggleOf('settings-help-improve').center.dx, lessThan(100));
    expect(toggleOf('haptics').center.dx, lessThan(100));
    expect(find.text('دستیار'), findsOneWidget);
    expect(find.textContaining('اطلاعات دستگاه'), findsOneWidget);
  });

  testWidgets('the Settings assistant rows sit under "ASSISTANT"', (
    tester,
  ) async {
    await _pumpSettingsRows(tester, const Locale('en'));
    expect(find.text('ASSISTANT'), findsOneWidget);
  });
}

/// The assistant rows of Diagnostics & Experiments under another switch row.
Future<void> _pumpSettingsRows(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                DiagnosticsSwitchRow(
                  key: const ValueKey('haptics'),
                  label: 'Haptics',
                  value: true,
                  onChanged: (_) {},
                ),
                const DiagnosticsAssistantRows(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
