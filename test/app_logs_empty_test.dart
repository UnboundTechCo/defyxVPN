// An empty app log says so. It showed a made-up "Sample log" line, which
// looked like a real entry right after Clear.
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/logs/presentation/log_clear_button.dart';
import 'package:defyx_vpn/features/logs/presentation/log_popup_content.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester, Locale locale) async {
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
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Center(child: LogPopupContent())),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(Log().clearLogs);
  tearDown(Log().clearLogs);

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('a cleared log says it is empty, then fills again, $locale', (
      tester,
    ) async {
      Log().addLog('[INFO] first line');
      await _pump(tester, locale);
      expect(find.text('[INFO] first line'), findsOne);
      expect(find.text(l10n.appLogsEmpty), findsNothing);

      await tester.tap(find.text(l10n.clear));
      await tester.pumpAndSettle();
      expect(find.text(l10n.appLogsEmpty), findsOne);
      expect(find.textContaining('[INFO]'), findsNothing);
      // Nothing left to clear.
      expect(find.byType(LogClearButton), findsNothing);

      Log().addLog('[INFO] second line');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('[INFO] second line'), findsOne);
      expect(find.text(l10n.appLogsEmpty), findsNothing);
      expect(find.byType(LogClearButton), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
