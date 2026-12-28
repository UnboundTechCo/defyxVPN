// The switch rows of Diagnostics & Experiments are spaced alike, the
// Assistant's too.
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_assistant_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';

void main() {
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);

  for (final language in ['en', 'fa']) {
    testWidgets('the Assistant rows are as far apart as the rest, $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            secureStorageProvider.overrideWithValue(FakeSecureStorage()),
            hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
            languageProvider.overrideWith(() => LanguageNotifier(prefs)),
          ],
          child: ScreenUtilInit(
            designSize: const Size(393, 852),
            builder: (_, _) => MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: DiagnosticsExperimentsDialog()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gaps = tester
          .widgetList(find.byType(DiagnosticsRowGap))
          .map((gap) => tester.getSize(find.byWidget(gap)).height)
          .toSet();
      expect(gaps, hasLength(1));

      final rows = find.descendant(
        of: find.byType(DiagnosticsAssistantRows),
        matching: find.byType(DiagnosticsSwitchRow),
      );
      expect(rows, findsNWidgets(2));
      expect(
        tester.getRect(rows.last).top - tester.getRect(rows.first).bottom,
        closeTo(gaps.single, 0.01),
      );
    });
  }
}
