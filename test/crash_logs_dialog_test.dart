// Settings › Diagnostics & Experiments opens the crashes kept on the device,
// which can be read, copied for support and cleared, in every language.
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/features/logs/application/crash_logs_provider.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_dialog.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

/// Kept crashes in memory.
class _Kept extends CrashLogArchive {
  _Kept(this.kept);

  List<CrashLog> kept;

  @override
  Future<List<CrashLog>> crashes() async => kept;

  @override
  Future<void> clear() async => kept = [];
}

class _Port implements SettingsUiPort {
  int crashLogsShown = 0;

  @override
  void showCrashLogs(BuildContext context) => crashLogsShown++;

  @override
  void showAppLogs(BuildContext context) {}

  @override
  void showDiagnostics(BuildContext context) {}
}

final _crash = (
  kind: CrashLogKind.core,
  at: DateTime(2026, 12, 26, 10, 12),
  text: 'panic: boom\n\ngoroutine 1 [running]:\n\tmain.go:7',
);

Future<void> _pump(
  WidgetTester tester,
  Locale locale,
  Widget home,
  List<Override> overrides,
) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
        languageProvider.overrideWith(() => LanguageNotifier(prefs)),
        ...overrides,
      ],
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: home),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final copied = <Object?>[];
  setUp(copied.clear);

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('Diagnostics & Experiments opens the crash logs, $locale', (
      tester,
    ) async {
      final port = _Port();
      await _pump(tester, locale, const DiagnosticsExperimentsDialog(), [
        settingsUiPortProvider.overrideWithValue(port),
      ]);
      final row = find.text(l10n.crashLogs.toUpperCase());
      await tester.ensureVisible(row);
      await tester.tap(row);
      expect(port.crashLogsShown, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a kept crash is shown, copied and cleared, $locale', (
      tester,
    ) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text']);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pump(tester, locale, const CrashLogsDialog(), [
        crashLogArchiveProvider.overrideWithValue(_Kept([_crash])),
      ]);

      expect(find.text('${l10n.crashLogCore} · 2026-12-26 10:12'), findsOne);
      final goLine = find.text('panic: boom');
      expect(goLine, findsOne);
      // Go's output reads left to right in every language.
      expect(Directionality.of(tester.element(goLine)), TextDirection.ltr);

      await tester.tap(find.text(l10n.copyLogs));
      await tester.pump();
      expect(copied.single, contains('main.go:7'));
      expect(copied.single, startsWith(l10n.crashLogCore));
      await tester.pump(const Duration(seconds: 10));

      await tester.tap(find.text(l10n.clear));
      await tester.pumpAndSettle();
      expect(find.text(l10n.crashLogsEmpty), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
