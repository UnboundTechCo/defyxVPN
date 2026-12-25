// The language menu in Diagnostics & Experiments opens, scrolls and closes
// with a choice, on a tall screen and on one too short for all languages.
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_language_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/language_menu_option.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final locale in const [Locale('en'), Locale('fa')]) {
    for (final height in const [852.0, 420.0]) {
      testWidgets('opens, scrolls and takes a choice, $locale, $height high', (
        tester,
      ) async {
        tester.view.physicalSize = Size(393, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            languageProvider.overrideWith(() => LanguageNotifier(prefs)),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: ScreenUtilInit(
              designSize: const Size(393, 852),
              builder: (_, _) => MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const Scaffold(body: DiagnosticsLanguageRow()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = lookupAppLocalizations(locale);
        await tester.tap(find.text(l10n.language.toUpperCase()));
        await tester.pumpAndSettle();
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
        expect(container.read(languageProvider).isAutoDetect, isFalse);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
