import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog_handler.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

/// An app with toasts to run the update dialog and its toasts in; returns
/// its strings.
Future<AppLocalizations> pumpUpdateApp(
  WidgetTester tester, {
  Locale? locale,
}) async {
  late AppLocalizations l10n;
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ToastificationWrapper(
      // As in app.dart: one toast at a time, a new one replaces it.
      config: const ToastificationConfig(maxToastLimit: 1),
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (context, child) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const Scaffold(body: SizedBox());
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return l10n;
}

/// Settles, also through the toast's entrance, which runs on timers.
Future<void> settleUpdateUi(WidgetTester tester) async {
  await tester.pumpAndSettle();
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Runs an update check that finds [prompt].
Future<void> checkUpdates(WidgetTester tester, UpdatePrompt prompt) async {
  final context = tester.element(find.byType(Scaffold));
  UpdateDialogHandler.checkAndShowUpdates(
    context,
    () async => (prompt: prompt, changeLog: null),
  );
  await settleUpdateUi(tester);
}

/// Lets the toasts' auto-close timers run out so none outlives the test.
Future<void> waitOutToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 15));
  await tester.pumpAndSettle();
}
