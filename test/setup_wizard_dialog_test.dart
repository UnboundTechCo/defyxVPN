import 'dart:async';

import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard/setup_wizard_step.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late BuildContext appContext;
  late AppLocalizations l10n;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            appContext = context;
            l10n = AppLocalizations.of(context);
            return const Scaffold();
          },
        ),
      ),
    );
  }

  Icon? checkOf(WidgetTester tester, String title) {
    final row = find.ancestor(of: find.text(title), matching: find.byType(Row));
    final icon = find.descendant(
      of: row.first,
      matching: find.byIcon(Icons.check_rounded),
    );
    return icon.evaluate().isEmpty ? null : tester.widget<Icon>(icon);
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('runs the steps in order, ticks each, then closes', (
    tester,
  ) async {
    await pumpApp(tester);
    final flowline = Completer<void>();
    final config = Completer<void>();
    final closed = SetupWizardDialog.show(
      appContext,
      steps: [
        SetupWizardStep(title: (l) => l.setupWizardStepProfile),
        SetupWizardStep(
          title: (l) => l.setupWizardStepFlowline,
          run: () => flowline.future,
        ),
        SetupWizardStep(
          title: (l) => l.setupWizardStepConfiguration,
          run: () => config.future,
        ),
      ],
    );
    await tester.pump();

    expect(find.text(l10n.setupWizardTitle), findsOneWidget);
    expect(checkOf(tester, l10n.setupWizardStepProfile), isNotNull);
    expect(checkOf(tester, l10n.setupWizardStepFlowline), isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // A tap outside does not close it.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(find.text(l10n.setupWizardTitle), findsOneWidget);

    flowline.complete();
    await tester.pump();
    expect(checkOf(tester, l10n.setupWizardStepFlowline), isNotNull);
    expect(checkOf(tester, l10n.setupWizardStepConfiguration), isNull);

    config.complete();
    await tester.pump();
    // About a second passes between two steps, so each tick is seen.
    expect(checkOf(tester, l10n.setupWizardStepConfiguration), isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(checkOf(tester, l10n.setupWizardStepConfiguration), isNotNull);

    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text(l10n.setupWizardTitle), findsNothing);
    await closed;
  });

  testWidgets('a failing step still lets the user into the app', (
    tester,
  ) async {
    await pumpApp(tester);
    var ranAfterFailure = false;
    SetupWizardDialog.show(
      appContext,
      steps: [
        SetupWizardStep(
          title: (l) => l.setupWizardStepFlowline,
          run: () async => throw StateError('offline'),
        ),
        SetupWizardStep(
          title: (l) => l.setupWizardStepConfiguration,
          run: () async => ranAfterFailure = true,
        ),
      ],
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(ranAfterFailure, isTrue);
    expect(find.text(l10n.setupWizardTitle), findsNothing);
  });

  testWidgets('the privacy notice stays open on a tap outside it', (
    tester,
  ) async {
    await pumpApp(tester);
    PrivacyNoticeDialog.show(appContext, () async => true);
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyNoticeTitle), findsOneWidget);
  });
}
