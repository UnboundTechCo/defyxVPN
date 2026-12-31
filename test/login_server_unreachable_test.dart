// A login that never reaches the server says what to do, in the app's
// language. The core's own words for it are English.
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login_by_code.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_page_harness.dart';
import 'helpers/test_device.dart';

void main() {
  /// Fills [fields] of [page] in, logs in, and lets the toast it shows go.
  Future<void> expectToldWhatToDo(
    WidgetTester tester,
    Widget page,
    List<String> fields,
  ) async {
    useDeviceId('device');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.defyx.vpn'),
      (_) async => '{"error":"No way there","code":"SERVER_UNREACHABLE"}',
    );
    await pumpPremiumPage(tester, page, locale: const Locale('fa'));
    final l10n = lookupAppLocalizations(const Locale('fa'));

    for (final (index, text) in fields.indexed) {
      await tester.enterText(find.byType(TextField).at(index), text);
    }
    await tester.tap(find.text(l10n.login));
    await tester.pumpAndSettle();
    expect(find.text(l10n.loginServerUnreachable), findsOneWidget);
    expect(find.textContaining('No way there'), findsNothing);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  testWidgets('with a code', (tester) async {
    await expectToldWhatToDo(
      tester,
      PremiumLoginByCode(navigateToLogin: () {}),
      ['123456'],
    );
  });

  testWidgets('with an email and a password', (tester) async {
    await expectToldWhatToDo(
      tester,
      Consumer(
        builder: (_, ref, _) =>
            PremiumLogin(ref: ref, navigateToLoginByCode: () {}),
      ),
      ['someone@example.com', 'password'],
    );
  });
}
