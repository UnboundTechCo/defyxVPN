// A crash report names the screen the user is on: once the Premium page,
// opened over Home with the crown, is closed, that is Home again.
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_landing_harness.dart';

final _crown = find.byWidgetPredicate(
  (widget) => widget is DefyxNavItem && widget.screen == AppScreen.premium,
);

void main() {
  // The crown is one of the features this build may hide.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);

  for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
    ('its ×', (t) => t.tap(find.byKey(const ValueKey('premium-close')))),
    ('the system Back', (t) => t.binding.handlePopRoute()),
  ]) {
    testWidgets('closed with $name, Premium is no longer the screen', (
      tester,
    ) async {
      final router = premiumRouter(DefyxVPNRoutes.main.route);
      final container = await pumpPremium(
        tester,
        router,
        loggedIn: false,
        overrides: [
          routerProvider.overrideWithValue(router),
          currentRouteOverride,
        ],
      );
      // What CrashContext writes to the 'screen' key.
      final screens = <String>[];
      container.listen(
        currentRouteProvider,
        (_, route) => screens.add(Uri.parse(route).path),
        fireImmediately: true,
      );

      await tester.tap(_crown);
      await tester.pumpAndSettle();
      expect(find.byType(PremiumLandingScreen), findsOneWidget);
      await close(tester);
      await tester.pumpAndSettle();

      expect(find.byType(PremiumLandingScreen), findsNothing);
      expect(screens, [
        DefyxVPNRoutes.main.route,
        DefyxVPNRoutes.premium.route,
        DefyxVPNRoutes.main.route,
      ]);
    });
  }
}
