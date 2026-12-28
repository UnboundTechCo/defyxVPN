// Golden: the connection methods as the app sorts them, with the note above
// each list that says by what, in English and mirrored in Persian.
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_fonts.dart';
import '../helpers/sorted_methods.dart';
import 'golden_harness.dart';

void main() {
  for (final language in ['en', 'fa']) {
    testWidgets('sorted methods $language', (tester) async {
      await loadAppFonts();
      useAppFontFor(language);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final group =
          defaultConnectionMethodGroup(
            sortedMethodsFlowline,
            SettingsText(),
            null,
          ).copyWith(
            title: lookupAppLocalizations(
              Locale(language),
            ).settingsConnectionMethod,
            bestMethods: ['A'],
            expanded: {'section:builtIn': true, 'plan:g': true},
          );
      await pumpGolden(
        tester,
        SingleChildScrollView(
          child: SettingsGroupWidget(
            group: group,
            onToggle: (_, _) {},
            onReorderBlocks: (_, _, _) {},
            onTogglePlan: (_) {},
            onExpandedChange: (_, _) {},
          ),
        ),
        device: GoldenDevice.phone,
        locale: Locale(language),
        overrides: [hapticsProvider.overrideWith(() => HapticsNotifier(prefs))],
      );
      await tester.pumpAndSettle();
      await loadAssets(tester);
      await expectLater(
        // With the page behind them: their names are white.
        find.byType(Scaffold),
        matchesGoldenFile(
          goldenFile('sorted_methods_$language', GoldenDevice.phone),
        ),
      );
    }, skip: goldenSkip != false);
  }
}
