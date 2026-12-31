// The Diagnostics & Experiments dialog on a phone, for its tests.
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_secure_storage.dart';

/// The dialog in [locale], on a device where [stored] was chosen before.
Future<ProviderContainer> pumpDiagnosticsDialog(
  WidgetTester tester,
  Locale locale, {
  Map<String, Object> stored = const {},
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(FakeSecureStorage()),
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
  return container;
}

/// The dialog's switch called [label].
Finder diagnosticsSwitch(String label) => find.byWidgetPredicate(
  (widget) => widget is LabeledSwitch && widget.label == label,
);
