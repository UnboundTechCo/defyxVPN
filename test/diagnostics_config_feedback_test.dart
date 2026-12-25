// Diagnostics & Experiments has the switch for the configuration feedback
// question: on by default, and a tap turns the question off.
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the feedback switch is on, and turns off, $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
          languageProvider.overrideWith(() => LanguageNotifier(prefs)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: ScreenUtilInit(
            designSize: const Size(393, 852),
            builder: (_, _) => MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: DiagnosticsExperimentsDialog()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = lookupAppLocalizations(locale);
      final row = find.byWidgetPredicate(
        (widget) =>
            widget is LabeledSwitch &&
            widget.label == l10n.settingsConfigFeedback,
      );
      expect(row, findsOneWidget);
      expect(tester.widget<LabeledSwitch>(row).value, isTrue);

      await tester.tap(
        find.descendant(of: row, matching: find.byType(DefyxSwitch)),
      );
      await tester.pumpAndSettle();
      expect(container.read(configFeedbackSettingProvider), isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
