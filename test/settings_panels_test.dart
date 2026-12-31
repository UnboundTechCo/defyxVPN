// The settings panels: each closes back to the row it opened from, and its
// switches keep the choices that were made before the panels existed.
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';

const _english = Locale('en');
final _en = lookupAppLocalizations(_english);

typedef _Close = Future<void> Function(WidgetTester tester, String button);

final _closings = <String, _Close>{
  'its button': (tester, button) => tester.tap(find.text(button)),
  'Back': (tester, _) => tester.binding.handlePopRoute(),
  'a tap beside it': (tester, _) => tester.tapAt(const Offset(4, 4)),
};

/// Each switch by the key it has always been stored under, with the panel
/// it is in.
final _switches = {
  'quality_checks_enabled': (
    _en.settingsHealthChecks,
    _en.settingsQualityChecks,
  ),
  'config_feedback_enabled': (
    _en.settingsHealthChecks,
    _en.settingsConfigFeedback,
  ),
  'telemetry_consent': (_en.settingsPrivacy, _en.settingsShareDiagnostics),
  'assistant_share_details': (_en.settingsPrivacy, _en.assistantShareDetails),
  'assistant_training': (_en.settingsPrivacy, _en.assistantHelpImprove),
};

void main() {
  setUpAll(loadAppFonts);
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  for (final (title, button) in [
    (_en.settingsHealthChecks, _en.gotIt),
    (_en.settingsPrivacy, _en.gotIt),
    (_en.appLogs, _en.close),
  ]) {
    for (final MapEntry(key: how, value: close) in _closings.entries) {
      testWidgets('$title closes with $how, back to its row', (tester) async {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        await pumpAppSettings(tester, _english);
        final row = Focus.of(tester.element(find.text(title.toUpperCase())))
          ..requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOne);
        expect(row.hasFocus, isFalse);

        await close(tester, button);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(row.hasPrimaryFocus, isTrue);
      });
    }
  }

  for (final MapEntry(key: key, value: (panel, label)) in _switches.entries) {
    for (final chosen in [true, false]) {
      testWidgets('$key stays ${chosen ? 'on' : 'off'}, and a tap stores the '
          'other choice', (tester) async {
        await pumpAppSettings(tester, _english, stored: {key: chosen});
        await openAppSetting(tester, panel);
        final control = find.descendant(
          of: panelSwitch(label),
          matching: find.byType(DefyxSwitch),
        );
        expect(tester.widget<DefyxSwitch>(control).value, chosen);

        await tester.tap(control);
        await tester.pumpAndSettle();
        expect(tester.widget<DefyxSwitch>(control).value, !chosen);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(key), !chosen);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final chosen in [true, false]) {
    testWidgets('haptic feedback stays ${chosen ? 'on' : 'off'}, and a tap '
        'stores the other choice', (tester) async {
      await pumpAppSettings(
        tester,
        _english,
        stored: {'haptics_enabled': chosen},
      );
      final control = find.byType(DefyxSwitch);
      expect(tester.widget<DefyxSwitch>(control).value, chosen);
      await openAppSetting(tester, _en.settingsHapticFeedback);
      expect(tester.widget<DefyxSwitch>(control).value, !chosen);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('haptics_enabled'), !chosen);
    });
  }

  testWidgets('without a choice only the automatic checks are off', (
    tester,
  ) async {
    await pumpAppSettings(tester, _english);
    final on = <String>{};
    for (final panel in {_en.settingsHealthChecks, _en.settingsPrivacy}) {
      await openAppSetting(tester, panel);
      for (final MapEntry(key: key, value: (_, label)) in _switches.entries) {
        final control = find.descendant(
          of: panelSwitch(label),
          matching: find.byType(DefyxSwitch),
        );
        if (control.evaluate().isEmpty) continue;
        if (tester.widget<DefyxSwitch>(control).value) on.add(key);
      }
      await tester.tap(find.text(_en.gotIt));
      await tester.pumpAndSettle();
    }
    expect(on, _switches.keys.toSet()..remove('quality_checks_enabled'));
  });
}
