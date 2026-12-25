import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_in_app_update_gateway.dart';

/// A build without an in-app flow: Update opens the store page.
AppUpdater storeLinkUpdater() => fakeAppUpdater(null, []);

void main() {
  late AppLocalizations l10n;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (context, child) => MaterialApp(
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
    );
    await tester.pumpAndSettle();
  }

  Future<void> checkUpdates(WidgetTester tester, UpdatePrompt prompt) async {
    final context = tester.element(find.byType(Scaffold));
    UpdateDialogHandler.checkAndShowUpdates(
      context,
      () async => (prompt: prompt, changeLog: null),
    );
    await tester.pumpAndSettle();
  }

  Future<void> closeRequiredDialog(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  }

  Future<void> dismiss(WidgetTester tester) async {
    await tester.tap(find.text(l10n.notNow));
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UpdateDialogHandler.startNewLaunch(updater: storeLinkUpdater);
  });

  testWidgets('no prompt shows nothing', (tester) async {
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.none);
    expect(find.text(l10n.updateAvailable), findsNothing);
    expect(find.text(l10n.updateRequired), findsNothing);
  });

  testWidgets('a required update shows a dialog without a way to dismiss it', (
    tester,
  ) async {
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.required);
    expect(find.text(l10n.updateRequired), findsOneWidget);
    expect(find.text(l10n.notNow), findsNothing);
    await closeRequiredDialog(tester);
  });

  testWidgets('a required update shows on every check', (tester) async {
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.required);
    await closeRequiredDialog(tester);

    await checkUpdates(tester, UpdatePrompt.required);
    expect(find.text(l10n.updateRequired), findsOneWidget);
    await closeRequiredDialog(tester);
  });

  testWidgets('a recommended update shows once per launch', (tester) async {
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.recommended);
    expect(find.text(l10n.updateAvailable), findsOneWidget);
    await dismiss(tester);

    await checkUpdates(tester, UpdatePrompt.recommended);
    expect(find.text(l10n.updateAvailable), findsNothing);
  });

  testWidgets('a recommended update shows again at the next launch', (
    tester,
  ) async {
    final lastShown = DateTime.now().subtract(const Duration(hours: 1));
    SharedPreferences.setMockInitialValues({
      'update_reminder_shown_at': lastShown.millisecondsSinceEpoch,
    });
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.recommended);
    await dismiss(tester);

    UpdateDialogHandler.startNewLaunch(updater: storeLinkUpdater);
    await checkUpdates(tester, UpdatePrompt.recommended);
    expect(find.text(l10n.updateAvailable), findsOneWidget);
    await dismiss(tester);
  });

  testWidgets('a newer version shows once, then waits out the interval', (
    tester,
  ) async {
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    expect(find.text(l10n.updateAvailable), findsOneWidget);
    await dismiss(tester);

    UpdateDialogHandler.startNewLaunch(updater: storeLinkUpdater);
    await checkUpdates(tester, UpdatePrompt.available);
    expect(find.text(l10n.updateAvailable), findsNothing);
  });

  testWidgets('a newer version comes back after the interval', (tester) async {
    final lastShown = DateTime.now().subtract(
      updateReminderInterval + const Duration(minutes: 1),
    );
    SharedPreferences.setMockInitialValues({
      'update_reminder_shown_at': lastShown.millisecondsSinceEpoch,
    });
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    expect(find.text(l10n.updateAvailable), findsOneWidget);
    await dismiss(tester);
  });

  testWidgets('a newer version is not repeated within the interval', (
    tester,
  ) async {
    final lastShown = DateTime.now().subtract(
      updateReminderInterval - const Duration(hours: 1),
    );
    SharedPreferences.setMockInitialValues({
      'update_reminder_shown_at': lastShown.millisecondsSinceEpoch,
    });
    await pumpApp(tester);
    await checkUpdates(tester, UpdatePrompt.available);
    expect(find.text(l10n.updateAvailable), findsNothing);
  });
}
