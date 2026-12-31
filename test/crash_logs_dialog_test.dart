// The crashes kept on the device can be read, copied for support and
// cleared, in every language.
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_row.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';
import 'helpers/copied_text.dart';

final _crash = (
  kind: CrashLogKind.core,
  at: DateTime(2026, 12, 26, 10, 12),
  text: 'panic: boom\n\ngoroutine 1 [running]:\n\tmain.go:7',
);

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('a kept crash is shown, copied and cleared, $locale', (
      tester,
    ) async {
      final copied = copiedTexts(tester);
      await pumpAppSettings(tester, locale, crashes: [_crash]);
      await openAppSetting(tester, l10n.appLogs);
      await tester.tap(find.byType(CrashLogsRow));
      await tester.pumpAndSettle();

      expect(find.text('${l10n.crashLogCore} · 2026-12-26 10:12'), findsOne);
      final goLine = find.text('panic: boom');
      expect(goLine, findsOne);
      // Go's output reads left to right in every language.
      expect(Directionality.of(tester.element(goLine)), TextDirection.ltr);

      await tester.tap(find.text(l10n.copyLogs).last);
      await tester.pump();
      expect(copied.single, startsWith('${l10n.crashLogCore} · '));
      expect(copied.single, endsWith('main.go:7'));
      await tester.pump(const Duration(seconds: 10));

      await tester.tap(find.text(l10n.clear).last);
      await tester.pumpAndSettle();
      expect(find.text(l10n.crashLogsEmpty), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
