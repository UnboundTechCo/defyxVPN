import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog_handler.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'helpers/fake_in_app_update_gateway.dart';

void main() {
  late AppLocalizations l10n;
  late FakeInAppUpdateGateway gateway;
  late List<String> storeOpens;

  Future<void> pumpApp(WidgetTester tester, {Locale? locale}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ToastificationWrapper(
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
  }

  /// Settles, also through the toast's entrance, which runs on timers.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> checkUpdates(WidgetTester tester, UpdatePrompt prompt) async {
    final context = tester.element(find.byType(Scaffold));
    UpdateDialogHandler.checkAndShowUpdates(
      context,
      () async => (prompt: prompt, changeLog: null),
    );
    await settle(tester);
  }

  /// Lets the toast's auto-close timer run out so no timer outlives the test.
  Future<void> waitOutToasts(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    gateway = FakeInAppUpdateGateway();
    storeOpens = [];
    UpdateDialogHandler.startNewLaunch(
      updater: () => fakeAppUpdater(gateway, storeOpens),
    );
  });

  testWidgets('an accepted optional update downloads, then offers a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    await tester.tap(find.text(l10n.updateNow));
    await settle(tester);

    expect(find.text(l10n.updateAvailable), findsNothing);
    expect(gateway.calls, ['download']);
    expect(find.text(l10n.updateReadyToInstall), findsOneWidget);

    await tester.tap(find.text(l10n.updateRestart.toUpperCase()));
    await tester.pumpAndSettle();
    expect(gateway.calls, ['download', 'installDownloaded']);
    await waitOutToasts(tester);
  });

  testWidgets('a required update installs at once and keeps its dialog', (
    tester,
  ) async {
    gateway.installNowStep = UpdateStep.declined;
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.required);
    await tester.tap(find.text(l10n.updateNow));
    await tester.pumpAndSettle();

    expect(gateway.calls, ['installNow']);
    expect(find.text(l10n.updateRequired), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('a finished download is offered once instead of the dialog', (
    tester,
  ) async {
    gateway.state = InAppUpdateState.downloaded;
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.recommended);
    expect(find.text(l10n.updateAvailable), findsNothing);
    expect(find.text(l10n.updateReadyToInstall), findsOneWidget);
    await waitOutToasts(tester);

    await checkUpdates(tester, UpdatePrompt.recommended);
    expect(find.text(l10n.updateReadyToInstall), findsNothing);
    expect(find.text(l10n.updateAvailable), findsNothing);
  });

  testWidgets('a build without an in-app flow opens the store page', (
    tester,
  ) async {
    UpdateDialogHandler.startNewLaunch(
      updater: () => fakeAppUpdater(null, storeOpens),
    );
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    await tester.tap(find.text(l10n.updateNow));
    await tester.pumpAndSettle();

    expect(storeOpens, ['openStorePage']);
    expect(find.text(l10n.updateReadyToInstall), findsNothing);
  });

  testWidgets('the restart offer reads in Persian, right to left', (
    tester,
  ) async {
    gateway.state = InAppUpdateState.downloaded;
    await pumpApp(tester, locale: const Locale('fa'));
    await checkUpdates(tester, UpdatePrompt.available);
    final message = find.text(l10n.updateReadyToInstall);
    expect(message, findsOneWidget);
    expect(l10n.localeName, 'fa');
    expect(Directionality.of(tester.element(message)), TextDirection.rtl);
    await waitOutToasts(tester);
  });
}
