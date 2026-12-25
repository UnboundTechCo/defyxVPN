import 'dart:async';

import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_in_app_update_gateway.dart';
import 'helpers/update_dialog_harness.dart';

/// The app downloading an update itself (GitHub APK, Windows installer,
/// AppImage): the dialog shows the size and the download's progress.
void main() {
  late FakeInAppUpdateGateway gateway;
  late List<String> storeOpens;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    gateway = FakeInAppUpdateGateway(size: 44564480);
    storeOpens = [];
    UpdateDialogHandler.startNewLaunch(
      updater: () => fakeAppUpdater(gateway, storeOpens),
    );
  });

  testWidgets('the dialog tells the download size first', (tester) async {
    final l10n = await pumpUpdateApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);

    expect(find.text(l10n.updateDownloadSize('42.5')), findsOneWidget);
    expect(gateway.calls, isEmpty);
    await tester.tap(find.text(l10n.notNow));
    await tester.pumpAndSettle();
  });

  testWidgets('a required update shows its progress on the button', (
    tester,
  ) async {
    // Made in the test's zone, so completing it resumes the download.
    gateway.holdDownload = Completer<void>();
    final l10n = await pumpUpdateApp(tester);
    await checkUpdates(tester, UpdatePrompt.required);
    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();

    final label = find.text(l10n.updateDownloadProgress(42));
    expect(label, findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.ancestor(of: label, matching: find.byType(ElevatedButton)),
    );
    expect(button.onPressed, isNull);

    gateway.holdDownload!.complete();
    await tester.pumpAndSettle();
    expect(gateway.calls, ['download', 'installNow']);
    expect(find.text(l10n.updateNow), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('an optional download is told, then offered when ready', (
    tester,
  ) async {
    // Made in the test's zone, so completing it resumes the download.
    gateway.holdDownload = Completer<void>();
    final l10n = await pumpUpdateApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    await tester.tap(find.text(l10n.updateNow));
    await settleUpdateUi(tester);
    expect(find.text(l10n.updateDownloading), findsOneWidget);

    gateway.holdDownload!.complete();
    await settleUpdateUi(tester);
    expect(find.text(l10n.updateReadyToInstall), findsOneWidget);
    await waitOutToasts(tester);
  });

  testWidgets('a Restart that did not install is offered again', (
    tester,
  ) async {
    gateway
      ..state = InAppUpdateState.downloaded
      ..installDownloadedStep = UpdateStep.declined;
    final l10n = await pumpUpdateApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    await tester.tap(find.text(l10n.updateRestart.toUpperCase()));
    await settleUpdateUi(tester);
    await waitOutToasts(tester);

    await checkUpdates(tester, UpdatePrompt.available);
    expect(find.text(l10n.updateReadyToInstall), findsOneWidget);
    await waitOutToasts(tester);
  });

  testWidgets('size and progress read in Persian', (tester) async {
    // Made in the test's zone, so completing it resumes the download.
    gateway.holdDownload = Completer<void>();
    final l10n = await pumpUpdateApp(tester, locale: const Locale('fa'));
    await checkUpdates(tester, UpdatePrompt.required);
    final size = find.text(l10n.updateDownloadSize('42.5'));
    expect(size, findsOneWidget);
    expect(Directionality.of(tester.element(size)), TextDirection.rtl);

    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();
    expect(find.text(l10n.updateDownloadProgress(42)), findsOneWidget);
    gateway.holdDownload!.complete();
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  });
}
