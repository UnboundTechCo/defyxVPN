// The group "App" at the end of the settings page: the language, haptic
// feedback on phones, and the ways to the panels and the logs.
import 'package:defyx_vpn/features/logs/presentation/log_popup_content.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/health_checks_panel.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/privacy_panel.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';

List<String> _rows(WidgetTester tester) => [
  for (final row in tester.widgetList<SettingsItemWidget>(
    find.byType(SettingsItemWidget),
  ))
    row.item.title,
];

void main() {
  setUpAll(loadAppFonts);
  const english = Locale('en');
  final en = lookupAppLocalizations(english);

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('its rows, whole and in reading direction, $locale', (
      tester,
    ) async {
      await pumpAppSettings(tester, locale);
      expect(find.text(l10n.settingsAppGroup), findsOne);
      expect(_rows(tester), [
        l10n.language,
        l10n.settingsHapticFeedback,
        l10n.settingsHealthChecks,
        l10n.settingsPrivacy,
        l10n.appLogs,
      ]);
      for (final title in _rows(tester)) {
        // Titles of more than 20 characters are cut short.
        final words = tester.getRect(find.text(title.toUpperCase()));
        final row = tester.getRect(
          find.byWidgetPredicate(
            (widget) =>
                widget is SettingsItemWidget && widget.item.title == title,
          ),
        );
        if (locale.languageCode == 'fa') {
          expect(words.center.dx, greaterThan(row.center.dx), reason: title);
        } else {
          expect(words.center.dx, lessThan(row.center.dx), reason: title);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('only phones have haptic feedback', (tester) async {
    await pumpAppSettings(tester, english);
    final isPhone =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    expect(_rows(tester).contains(en.settingsHapticFeedback), isPhone);
  }, variant: TargetPlatformVariant.all());

  testWidgets('Privacy is missing where it would be empty', (tester) async {
    await pumpAppSettings(tester, english, assistant: false, reports: false);
    expect(_rows(tester), isNot(contains(en.settingsPrivacy)));
    expect(_rows(tester), contains(en.appLogs));
  });

  for (final (what, build) in const [
    ('the assistant', (assistant: true, reports: false)),
    ('reports', (assistant: false, reports: true)),
  ]) {
    testWidgets('Privacy is there for $what alone', (tester) async {
      await pumpAppSettings(
        tester,
        english,
        assistant: build.assistant,
        reports: build.reports,
      );
      await openAppSetting(tester, en.settingsPrivacy);
      expect(
        panelSwitch(en.settingsShareDiagnostics),
        build.reports ? findsOne : findsNothing,
      );
      expect(
        panelSwitch(en.assistantHelpImprove),
        build.assistant ? findsOne : findsNothing,
      );
      expect(
        find.text(en.settingsAssistantSection.toUpperCase()),
        build.assistant ? findsOne : findsNothing,
      );
    });
  }

  for (final (title, page) in [
    (en.settingsHealthChecks, HealthChecksPanel),
    (en.settingsPrivacy, PrivacyPanel),
    (en.appLogs, LogPopupContent),
  ]) {
    testWidgets('$title opens straight from its row', (tester) async {
      await pumpAppSettings(tester, english);
      await openAppSetting(tester, title);
      expect(find.byType(page), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
