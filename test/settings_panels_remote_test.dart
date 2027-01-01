// The settings page's last group and its panels with a TV remote.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';

const _english = Locale('en');
final _en = lookupAppLocalizations(_english);

Finder _switchOf(String label) =>
    find.descendant(of: panelSwitch(label), matching: find.byType(DefyxSwitch));

bool _isOn(WidgetTester tester, String label) =>
    tester.widget<DefyxSwitch>(_switchOf(label)).value;

/// Whether the remote is on [part] or on something inside it.
bool _hasFocus(WidgetTester tester, Finder part) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final target = tester.element(part);
  if (focused == target) return true;
  var inside = false;
  focused.visitAncestorElements((above) {
    inside = above == target;
    return !inside;
  });
  return inside;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Moves the remote to the page's row called [title].
Future<void> _goTo(WidgetTester tester, String title) async {
  Focus.of(tester.element(find.text(title.toUpperCase()))).requestFocus();
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    TvSupport.debugIsTv = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });
  tearDown(() {
    TvSupport.debugIsTv = false;
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  testWidgets('each row of the page is one stop', (tester) async {
    await pumpAppSettings(tester, _english);
    // A TV has nothing that vibrates.
    expect(find.text(_en.settingsHapticFeedback.toUpperCase()), findsNothing);
    final titles = [
      _en.language,
      _en.settingsHealthChecks,
      _en.settingsPrivacy,
      _en.appLogs,
    ];
    await _goTo(tester, titles.first);
    for (final title in titles) {
      final row = Focus.of(tester.element(find.text(title.toUpperCase())));
      expect(row.hasPrimaryFocus, isTrue, reason: title);
      await _press(tester, LogicalKeyboardKey.arrowDown);
    }
  });

  testWidgets('no row takes the focus by itself', (tester) async {
    await pumpAppSettings(tester, _english);
    final language = find.text(_en.language.toUpperCase());
    expect(Focus.of(tester.element(language)).hasFocus, isFalse);
  });

  for (final (panel, labels) in [
    (
      _en.settingsHealthChecks,
      [_en.settingsQualityChecks, _en.settingsConfigFeedback],
    ),
    (
      _en.settingsPrivacy,
      [
        _en.settingsShareDiagnostics,
        _en.assistantShareDetails,
        _en.assistantHelpImprove,
      ],
    ),
  ]) {
    testWidgets('$panel starts on its first switch and ends on the button', (
      tester,
    ) async {
      await pumpAppSettings(tester, _english);
      await _goTo(tester, panel);
      await _press(tester, LogicalKeyboardKey.select);
      for (final label in labels) {
        expect(_hasFocus(tester, _switchOf(label)), isTrue, reason: label);
        final before = _isOn(tester, label);
        await _press(tester, LogicalKeyboardKey.select);
        expect(_isOn(tester, label), !before);
        await _press(tester, LogicalKeyboardKey.arrowDown);
      }
      await _press(tester, LogicalKeyboardKey.select);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('$panel: OK held on its row switches nothing', (tester) async {
      await pumpAppSettings(tester, _english);
      await _goTo(tester, panel);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      final before = _isOn(tester, labels.first);
      expect(_hasFocus(tester, _switchOf(labels.first)), isTrue);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(_isOn(tester, labels.first), before);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(_isOn(tester, labels.first), before);
    });
  }

  testWidgets('without the reports the assistant has the first switch', (
    tester,
  ) async {
    await pumpAppSettings(tester, _english, reports: false);
    await _goTo(tester, _en.settingsPrivacy);
    await _press(tester, LogicalKeyboardKey.select);
    expect(_hasFocus(tester, _switchOf(_en.assistantShareDetails)), isTrue);
  });

  testWidgets('on a phone nothing in a panel has the focus', (tester) async {
    TvSupport.debugIsTv = false;
    await pumpAppSettings(tester, _english);
    await openAppSetting(tester, _en.settingsHealthChecks);
    expect(_hasFocus(tester, _switchOf(_en.settingsQualityChecks)), isFalse);
  });
}
