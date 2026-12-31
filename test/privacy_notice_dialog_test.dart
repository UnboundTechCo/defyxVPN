import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/screen_reader.dart';

void main() {
  late AppLocalizations l10n;
  // The Firebase path, on every host: the Linux runner would go desktop.
  setUpAll(() => TelemetryConsent.isDesktopOverride = false);
  tearDownAll(() => TelemetryConsent.isDesktopOverride = null);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await TelemetryConsent.load(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return Scaffold(
              body: PrivacyNoticeDialog(onAccept: () async => true),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => ConsentRegion.requiresOptIn = false);

  testWidgets('elsewhere it says how to turn sharing off, and stores nothing', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.textContaining(l10n.privacyNoticeTelemetry), findsOneWidget);

    await tester.tap(find.text(l10n.privacyNoticeGotIt));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('telemetry_consent'), isNull);
    expect(TelemetryConsent.isGranted, isTrue);
  });

  testWidgets('in the EU it asks, unticked, and stores the answer', (
    tester,
  ) async {
    ConsentRegion.requiresOptIn = true;
    await open(tester);
    expect(
      find.textContaining(l10n.privacyNoticeTelemetryOptIn),
      findsOneWidget,
    );
    final box = find.byType(Checkbox);
    expect(tester.widget<Checkbox>(box).value, isFalse);
    // A screen reader hears the title and the question apart.
    expect(
      readScreen(tester),
      containsAllInOrder([
        'Privacy Notice [heading]',
        allOf(startsWith('Share usage statistics'), contains('not checked')),
        'Got it [button, press]',
      ]),
    );

    await tester.tap(find.text(l10n.privacyNoticeShareDiagnostics));
    await tester.pump();
    expect(tester.widget<Checkbox>(box).value, isTrue);

    await tester.tap(find.text(l10n.privacyNoticeGotIt));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('telemetry_consent'), isTrue);
    expect(TelemetryConsent.isGranted, isTrue);
  });

  testWidgets('in the EU, "Got it" without the tick keeps sharing off', (
    tester,
  ) async {
    ConsentRegion.requiresOptIn = true;
    await open(tester);
    await tester.tap(find.text(l10n.privacyNoticeGotIt));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('telemetry_consent'), isFalse);
    expect(TelemetryConsent.isGranted, isFalse);
  });
}
