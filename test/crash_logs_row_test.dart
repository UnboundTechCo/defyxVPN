// The crashes kept on the device open from the log: from a row under its
// title that is there only while there are any.
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_dialog.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_row.dart';
import 'package:defyx_vpn/features/logs/presentation/log_list_view.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';
import 'helpers/copied_text.dart';

const _english = Locale('en');
final _en = lookupAppLocalizations(_english);

List<CrashLog> _crashes(int count) => [
  for (var number = count; number > 0; number--)
    (
      kind: CrashLogKind.core,
      at: DateTime(2026, 12, 26, 10, number),
      text: 'panic: number $number',
    ),
];

/// Whether the log is seen; it keeps its place while the crashes lie over it.
bool _logShows(WidgetTester tester) => tester
    .widget<Visibility>(
      find.ancestor(
        of: find.byType(LogListView),
        matching: find.byType(Visibility),
      ),
    )
    .visible;

/// How often the page is darkened.
int _barriers(WidgetTester tester) => tester
    .widgetList<ModalBarrier>(find.byType(ModalBarrier))
    .where((barrier) => (barrier.color?.a ?? 0) > 0)
    .length;

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    Log().clearLogs();
    Log().addLog('[INFO] first line');
  });
  tearDown(Log().clearLogs);

  testWidgets('without crashes there is no row', (tester) async {
    await pumpAppSettings(tester, _english);
    await openAppSetting(tester, _en.appLogs);
    expect(find.text('[INFO] first line'), findsOne);
    expect(find.byType(CrashLogsRow), findsNothing);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('the row counts the crashes and opens them, $locale', (
      tester,
    ) async {
      await pumpAppSettings(tester, locale, crashes: _crashes(3));
      await openAppSetting(tester, l10n.appLogs);
      final count = locale.languageCode == 'fa' ? '۳' : '3';
      expect(
        find.descendant(
          of: find.byType(CrashLogsRow),
          matching: find.text(count),
        ),
        findsOne,
      );
      expect(_logShows(tester), isTrue);

      await tester.tap(find.byType(CrashLogsRow));
      await tester.pumpAndSettle();
      expect(find.byType(CrashLogsDialog), findsOne);
      expect(_logShows(tester), isFalse);
      expect(_barriers(tester), 1);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CrashLogsDialog), findsNothing);
      expect(_logShows(tester), isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('once the crashes are cleared the row is gone', (tester) async {
    await pumpAppSettings(tester, _english, crashes: _crashes(2));
    await openAppSetting(tester, _en.appLogs);
    await tester.tap(find.byType(CrashLogsRow));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(CrashLogsDialog),
        matching: find.text(_en.clear),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.close).last);
    await tester.pumpAndSettle();
    expect(find.byType(CrashLogsRow), findsNothing);
    expect(find.text('[INFO] first line'), findsOne);
  });

  testWidgets('the log closes with what it shows', (tester) async {
    await pumpAppSettings(tester, _english);
    await openAppSetting(tester, _en.appLogs);
    await tester.tap(find.text(_en.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.byType(LogListView), findsOne);
    expect(_logShows(tester), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(LogListView), findsNothing);
  });

  testWidgets('copying the log takes the three newest crashes with it', (
    tester,
  ) async {
    final copied = copiedTexts(tester);
    await pumpAppSettings(tester, _english, crashes: _crashes(5));
    await openAppSetting(tester, _en.appLogs);
    await tester.tap(find.text(_en.copyLogs));
    await tester.pump();
    expect(copied.single, startsWith('[INFO] first line\n\n'));
    expect(copied.single, contains('${_en.crashLogCore} · 2026-12-26 10:05'));
    expect(copied.single, contains('panic: number 3'));
    expect(copied.single, isNot(contains('panic: number 2')));
    expect(copied.single, endsWith('[Left out: older crashes: 2]'));
    // Until the toast is gone.
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the log reads left to right in Persian too', (tester) async {
    const persian = Locale('fa');
    await pumpAppSettings(tester, persian);
    await openAppSetting(tester, lookupAppLocalizations(persian).appLogs);
    final line = find.text('[INFO] first line');
    expect(Directionality.of(tester.element(line)), TextDirection.ltr);
    final box = tester.getRect(find.byType(LogListView));
    expect(tester.getRect(line).left, lessThan(box.left + 20));
  });
}
