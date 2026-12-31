// The language on the settings page: its menu opens under the row, scrolls
// and closes with a choice, on a tall screen and on one too short for all
// languages, and Back closes the menu before the page.
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/app_group/language_menu_option.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/app_group/language_row.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/app_settings_rig.dart';

void main() {
  setUpAll(loadAppFonts);
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    for (final height in const [852.0, 420.0]) {
      testWidgets('opens, scrolls and takes a choice, $locale, $height high', (
        tester,
      ) async {
        final container = await pumpAppSettings(
          tester,
          locale,
          size: Size(393, height),
        );
        expect(find.text(l10n.settingsAutoDetect), findsOne);
        await openAppSetting(tester, l10n.language);
        expect(tester.takeException(), isNull);
        expect(find.byType(LanguageMenuOption), findsWidgets);

        await tester.drag(
          find.byType(LanguageMenuOption).first,
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byType(LanguageMenuOption).last);
        await tester.pumpAndSettle();
        expect(find.byType(LanguageMenuOption), findsNothing);
        final chosen = container.read(languageProvider);
        expect(chosen.isAutoDetect, isFalse);
        expect(find.text(languageLabel(l10n, chosen.language)), findsOne);
        expect(find.text(l10n.settingsAutoDetect), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('its menu hangs under the end of the row, $locale', (
      tester,
    ) async {
      await pumpAppSettings(tester, locale);
      await openAppSetting(tester, l10n.language);
      final row = tester.getRect(find.byType(LanguageRow));
      final option = tester.getRect(find.byType(LanguageMenuOption).first);
      expect(option.top, inInclusiveRange(row.bottom, row.bottom + 12));
      if (locale.languageCode == 'fa') {
        expect(option.left, closeTo(row.left, 1));
      } else {
        expect(option.right, closeTo(row.right, 1));
      }
      expect(option.width, closeTo(180, 1));
      // The last language too.
      final options = find.byType(LanguageMenuOption);
      expect(options.hitTestable(), findsNWidgets(options.evaluate().length));
    });
  }

  testWidgets('with a remote the menu has the focus, and Back gives it back', (
    tester,
  ) async {
    const english = Locale('en');
    final l10n = lookupAppLocalizations(english);
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await pumpAppSettings(tester, english);
    final row = Focus.of(tester.element(find.text(l10n.language.toUpperCase())))
      ..requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    final first = find.descendant(
      of: find.byType(LanguageMenuOption).first,
      matching: find.text(l10n.settingsAutoDetect),
    );
    expect(Focus.of(tester.element(first)).hasPrimaryFocus, isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LanguageMenuOption), findsNothing);
    expect(row.hasPrimaryFocus, isTrue);
  });

  testWidgets('a tap beside the menu only closes it', (tester) async {
    const english = Locale('en');
    final l10n = lookupAppLocalizations(english);
    await pumpAppSettings(tester, english);
    await openAppSetting(tester, l10n.language);
    await tester.tap(
      find.text(l10n.appLogs.toUpperCase()),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.byType(LanguageMenuOption), findsNothing);
    expect(find.byType(Dialog), findsNothing);
  });
}
