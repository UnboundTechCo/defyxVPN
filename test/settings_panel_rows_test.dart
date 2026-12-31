// The rows of the settings panels in every language: a note under each
// label, the switch beside them on the other side in Persian, and the rows
// spaced alike.
import 'dart:ui' show Tristate;

import 'package:defyx_vpn/features/settings/presentation/widgets/panels/panel_switch_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/settings_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';

/// The panels' titles, each with its labels and their notes.
Map<String, Map<String, String>> _panels(AppLocalizations l10n) => {
  l10n.settingsHealthChecks: {
    l10n.settingsQualityChecks: l10n.settingsQualityChecksNote,
    l10n.settingsConfigFeedback: l10n.settingsConfigFeedbackNote,
  },
  l10n.settingsPrivacy: {
    l10n.settingsShareDiagnostics: l10n.settingsShareDiagnosticsNote,
    l10n.assistantShareDetails: l10n.assistantShareDetailsNote,
    l10n.assistantHelpImprove: l10n.assistantHelpImproveNote,
  },
};

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocalizations.supportedLocales) {
    for (final MapEntry(key: title, value: notes) in _panels(
      lookupAppLocalizations(locale),
    ).entries) {
      testWidgets('$title: labels, notes and switches, $locale', (
        tester,
      ) async {
        await pumpAppSettings(tester, locale);
        await openAppSetting(tester, title);
        expect(
          find.descendant(
            of: find.byType(SettingsPanel),
            matching: find.text(title),
          ),
          findsOne,
        );
        expect(
          tester
              .widgetList<PanelSwitchRow>(find.byType(PanelSwitchRow))
              .map((row) => row.label),
          notes.keys,
        );

        for (final MapEntry(key: label, value: text) in notes.entries) {
          Rect rectOf(Finder part) => tester.getRect(
            find.descendant(of: panelSwitch(label), matching: part),
          );
          final name = rectOf(find.text(label.toUpperCase()));
          final note = rectOf(find.text(text));
          final control = rectOf(find.byType(DefyxSwitch));
          expect(note.top, inInclusiveRange(name.bottom, name.bottom + 6));
          expect(control.top, lessThan(name.bottom));
          if (locale.languageCode == 'fa') {
            expect(control.right, lessThan(note.left));
            expect(control.right, lessThan(name.left));
            expect(note.right, closeTo(name.right, 0.5));
          } else {
            expect(control.left, greaterThan(note.right));
            expect(control.left, greaterThan(name.right));
            expect(note.left, closeTo(name.left, 0.5));
          }
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the assistant has a heading over its rows, $locale', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(locale);
      await pumpAppSettings(tester, locale);
      await openAppSetting(tester, l10n.settingsPrivacy);
      final heading = tester.getRect(
        find.text(l10n.settingsAssistantSection.toUpperCase()),
      );
      final above = tester.getRect(panelSwitch(l10n.settingsShareDiagnostics));
      final below = tester.getRect(panelSwitch(l10n.assistantShareDetails));
      expect(heading.top, greaterThanOrEqualTo(above.bottom));
      expect(heading.bottom, lessThanOrEqualTo(below.top));
    });
  }

  testWidgets('screen readers read label, note and switch as one', (
    tester,
  ) async {
    const english = Locale('en');
    final l10n = lookupAppLocalizations(english);
    await pumpAppSettings(tester, english);
    await openAppSetting(tester, l10n.settingsHealthChecks);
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
