// The group "App" at the end of the settings page, with the panels and the
// logs that open from it, for their tests.
import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/features/logs/application/crash_logs_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/app_group/app_settings_group.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/panel_switch_row.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'app_fonts.dart';
import 'fake_secure_storage.dart';

/// Kept crashes in memory.
class KeptCrashes extends CrashLogArchive {
  KeptCrashes(this.kept);

  List<CrashLog> kept;

  @override
  Future<List<CrashLog>> crashes() async => kept;

  @override
  Future<void> clear() async => kept = [];
}

/// The page in [locale] on a device where [stored] was chosen before and
/// [crashes] are kept, in a build with the [assistant] that can send
/// [reports].
Future<ProviderContainer> pumpAppSettings(
  WidgetTester tester,
  Locale locale, {
  Map<String, Object> stored = const {},
  List<CrashLog> crashes = const [],
  bool assistant = true,
  bool reports = true,
  Size size = const Size(393, 852),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  AppFeatures.debugAssistant = assistant;
  addTearDown(AppFeatures.debugReset);
  // Tests have no address to send a desktop's reports to.
  TelemetryConsent.isDesktopOverride = !reports;
  addTearDown(() => TelemetryConsent.isDesktopOverride = null);
  useAppFontFor(locale.languageCode);
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await TelemetryConsent.load(prefs);

  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(FakeSecureStorage()),
      hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
      languageProvider.overrideWith(() => LanguageNotifier(prefs)),
      crashLogArchiveProvider.overrideWithValue(KeptCrashes(crashes)),
      ...appFeatureUiOverrides,
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(
          backgroundColor: Colors.black,
          body: SingleChildScrollView(child: AppSettingsGroup()),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp.router(
            routerConfig: router,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Taps the page's row called [title].
Future<void> openAppSetting(WidgetTester tester, String title) async {
  await tester.tap(find.text(title.toUpperCase()));
  await tester.pumpAndSettle();
}

/// The open panel's switch called [label].
Finder panelSwitch(String label) => find.byWidgetPredicate(
  (widget) => widget is PanelSwitchRow && widget.label == label,
);
