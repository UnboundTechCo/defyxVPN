// Diagnostics & Experiments has the switch for the quality checks: off until
// the user turns it on, with a note under its label on what they cost.
import 'dart:ui' show Tristate;

import 'package:defyx_vpn/features/settings/application/quality_checks_setting.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_fonts.dart';
import 'helpers/diagnostics_dialog_rig.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('the checks are off, and a tap turns them on, $locale', (
      tester,
    ) async {
      final container = await pumpDiagnosticsDialog(tester, locale);
      final row = diagnosticsSwitch(l10n.settingsQualityChecks);
      expect(tester.widget<LabeledSwitch>(row).value, isFalse);

      await tester.tap(
        find.descendant(of: row, matching: find.byType(DefyxSwitch)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<LabeledSwitch>(row).value, isTrue);
      expect(container.read(qualityChecksSettingProvider), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('quality_checks_enabled'), isTrue);
    });

    testWidgets('the note is under the label and beside the switch, $locale', (
      tester,
    ) async {
      useAppFontFor(locale.languageCode);
      await pumpDiagnosticsDialog(tester, locale);
      final row = diagnosticsSwitch(l10n.settingsQualityChecks);
      Rect rectOf(Finder part) =>
          tester.getRect(find.descendant(of: row, matching: part));
      final label = rectOf(find.text(l10n.settingsQualityChecks.toUpperCase()));
      final note = rectOf(find.text(l10n.settingsQualityChecksNote));
      final control = rectOf(find.byType(DefyxSwitch));

      expect(note.top, inInclusiveRange(label.bottom + 2, label.bottom + 6));
      expect(control.center.dy, closeTo(label.center.dy, 0.5));
      if (locale.languageCode == 'fa') {
        expect(control.right, lessThan(note.left));
        expect(note.right, closeTo(label.right, 0.5));
      } else {
        expect(control.left, greaterThan(note.right));
        expect(note.left, closeTo(label.left, 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('it comes right before the connection feedback', (tester) async {
    const english = Locale('en');
    final l10n = lookupAppLocalizations(english);
    await pumpDiagnosticsDialog(tester, english);
    final labels = tester
        .widgetList<LabeledSwitch>(find.byType(LabeledSwitch))
        .map((row) => row.label)
        .toList();
    expect(
      labels.indexOf(l10n.settingsConfigFeedback),
      labels.indexOf(l10n.settingsQualityChecks) + 1,
    );
  });

  testWidgets('screen readers read the label, the note and the switch as one', (
    tester,
  ) async {
    const english = Locale('en');
    final l10n = lookupAppLocalizations(english);
    await pumpDiagnosticsDialog(tester, english);
    final node = tester.getSemantics(find.text(l10n.settingsQualityChecksNote));
    expect(
      node.label,
      allOf(
        contains(l10n.settingsQualityChecks.toUpperCase()),
        contains(l10n.settingsQualityChecksNote),
      ),
    );
    expect(node.getSemanticsData().flagsCollection.isToggled, Tristate.isFalse);
  });
}
