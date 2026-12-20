import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/domain/assistant_preferences.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:defyx_vpn/features/support/domain/log_cleaner.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

final _share = find.byKey(const ValueKey('settings-share-details'));
final _improve = find.byKey(const ValueKey('settings-help-improve'));

/// Opens the switches from the chat's "Sharing settings" link.
Future<void> _openSharingSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('chat-sharing-settings')));
  await tester.pumpAndSettle();
}

Future<void> _closeDialog(WidgetTester tester) async {
  await tester.tap(find.text('Got it'));
  await tester.pumpAndSettle();
}

Future<void> _ask(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pump();
}

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  group('cleanLogs', () {
    test('removes what could point to a person or a server', () {
      const raw =
          '[INFO] connect vless://abc@srv:443?sni=x\n'
          '[INFO] mail me@example.org id 3f2b8c1e-9a0d-4c55-8e21-7b6f1d2a9c44\n'
          '[WARN] dial 185.12.34.56:443 and 2001:db8:85a3::8a2e:370:7334\n'
          '[INFO] host edge-7.cdn-example.net token AbCdEf0123456789GhIjKlMnOpQr\n'
          '[INFO] 12:30:45 App Version: 6.6.0+365 main.dart';
      final clean = cleanLogs(raw);
      for (final gone in [
        'vless',
        'example.org',
        '3f2b8c1e',
        '185.12',
        '2001:db8',
        'cdn-example',
        'AbCdEf0123',
      ]) {
        expect(clean, isNot(contains(gone)));
      }
      expect(clean, contains('[LINK]'));
      expect(clean, contains('[IP]:443'));
      expect(clean, contains('12:30:45 App Version: 6.6.0+365 main.dart'));
    });

    test('keeps only the newest lines', () {
      final raw = List.generate(10, (i) => 'line $i').join('\n');
      expect(cleanLogs(raw, maxLines: 3), 'line 7\nline 8\nline 9');
    });
  });

  test('without sharing, the device stays on the phone', () {
    final body = messageBody(
      'r1',
      'Hi',
      ChatDevice(platform: 'ios'),
      const AssistantPreferences(shareDetails: false, training: false),
    );
    expect(body, {
      'requestId': 'r1',
      'message': 'Hi',
      'shareDetails': false,
      'training': false,
    });
  });

  testWidgets('the chat links to the switches, both on; what is turned off '
      'there is sent', (tester) async {
    final api = FakeAssistantChatApi(chatOf([]));
    await pumpAssistantPanel(tester, api: api);
    expect(_share, findsNothing);

    await _openSharingSettings(tester);
    expect(find.text('SHARE MY ACCOUNT AND DEVICE DETAILS'), findsOneWidget);
    expect(find.text('HELP IMPROVE THE ASSISTANT'), findsOneWidget);
    await tester.tap(
      find.descendant(of: _share, matching: find.byType(DefyxSwitch)),
    );
    await tester.pump();
    await _closeDialog(tester);
    await _ask(tester, 'VPN?');
    expect(
      api.preferences.single,
      const AssistantPreferences(shareDetails: false),
    );

    await _openSharingSettings(tester);
    await tester.tap(
      find.descendant(of: _improve, matching: find.byType(DefyxSwitch)),
    );
    await tester.pump();
    await _closeDialog(tester);
    await _ask(tester, 'Still?');
    expect(
      api.preferences.last,
      const AssistantPreferences(shareDetails: false, training: false),
    );
  });

  testWidgets('in Persian the switches stay on the right', (tester) async {
    await pumpAssistantPanel(
      tester,
      api: FakeAssistantChatApi(chatOf([])),
      locale: const Locale('fa'),
    );
    await _openSharingSettings(tester);
    final row = tester.getRect(_share);
    final toggle = tester.getRect(
      find.descendant(of: _share, matching: find.byType(DefyxSwitch)),
    );
    expect(toggle.center.dx, greaterThan(row.right - 30));
    expect(find.textContaining('حساب و دستگاهم'), findsOneWidget);
  });

  testWidgets('a ticket carries the app logs, cleaned, only when asked', (
    tester,
  ) async {
    Log().addLog('[WARN] dial 185.12.34.56:443 failed');
    addTearDown(Log().clearLogs);
    final api = FakeAssistantChatApi(
      chatOf([question(1, 'VPN?'), reply(1, solved: true)]),
    );
    await pumpAssistantPanel(tester, api: api);
    await tester.tap(find.byKey(const ValueKey('chat-open-ticket')));
    await confirmTicket(tester, attachLogs: true);

    expect(api.tickets, [null]);
    final logs = api.ticketLogs.single!;
    expect(logs, contains('dial [IP]:443 failed'));
    expect(logs, isNot(contains('185.12')));
  });

  testWidgets('a question refused for no Premium says so', (tester) async {
    final api = FakeAssistantChatApi(chatOf([]))
      ..sendError = const ApiException('', statusCode: 403);
    await pumpAssistantPanel(tester, api: api);
    await _ask(tester, 'VPN?');
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(
      find.textContaining('Defyx Assistant is part of Premium'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });
}
