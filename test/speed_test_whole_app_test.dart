// Leaving a running speed test in the whole app, through its nav bar. What a
// left test still loads is in speed_test_leaving_test.dart.
import 'package:defyx_vpn/app/app.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_start_button.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/sorted_methods.dart';
import 'helpers/whole_app.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('going back to the main screen ends the test', (tester) async {
    final app = await WholeApp.open(tester, methods: sortedMethodsFlowline);
    await app.tap(find.text(lookupAppLocalizations(const Locale('en')).gotIt));
    await app.openTab(AppScreen.speedTest);
    final test = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    ).listen(speedTestProvider, (_, _) {});

    await tester.tap(find.byType(SpeedTestStartButton));
    await tester.pump();
    expect(test.read().step, SpeedTestStep.loading);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is DefyxNavItem && widget.screen == AppScreen.home,
      ),
    );
    await tester.pump();
    expect(test.read().step, SpeedTestStep.ready);

    // Nothing of it comes back; every request fails in this test, and a test
    // that still ran would say so.
    await app.wait(const Duration(seconds: 2));
    expect(test.read().hadError, isFalse);
    test.close();
  });
}
