import 'package:defyx_vpn/features/vpn/presentation/unofficial_copy_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/update_dialog_harness.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale: says it is a copy and offers the original', (
      tester,
    ) async {
      final l10n = await pumpUpdateApp(tester, locale: locale);
      Future<bool?> show() =>
          UnofficialCopyDialog.show(tester.element(find.byType(Scaffold)));

      var answer = show();
      await tester.pumpAndSettle();
      expect(find.text(l10n.unofficialCopyTitle), findsOneWidget);
      expect(find.text(l10n.unofficialCopyMessage), findsOneWidget);
      await tester.tap(find.text(l10n.unofficialCopyGetOriginal));
      await tester.pumpAndSettle();
      expect(await answer, isTrue);

      answer = show();
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.unofficialCopyDismiss));
      await tester.pumpAndSettle();
      expect(await answer, isFalse);
    });
  }
}
