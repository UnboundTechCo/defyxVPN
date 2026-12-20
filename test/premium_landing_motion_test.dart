import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_landing_harness.dart';

Finder get _premiumTab => find.byWidgetPredicate(
  (widget) => widget is DefyxNavItem && widget.screen == AppScreen.premium,
);

Future<void> _openPremium(WidgetTester tester) async {
  await pumpPremium(
    tester,
    premiumRouter(DefyxVPNRoutes.main.route),
    loggedIn: false,
  );
  await tester.tap(_premiumTab);
  await tester.pumpAndSettle();
}

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);

  testWidgets('Premium appears at once, without sliding in', (tester) async {
    await pumpPremium(
      tester,
      premiumRouter(DefyxVPNRoutes.main.route),
      loggedIn: false,
    );
    await tester.tap(_premiumTab);
    await tester.pump();
    await tester.pump();
    expect(tester.getTopLeft(find.byType(PremiumLandingScreen)), Offset.zero);
  });

  testWidgets('its title starts where the other pages\' headers do', (
    tester,
  ) async {
    await _openPremium(tester);
    final title = find.text('Premium');
    expect(tester.getTopLeft(title.first).dy, closeTo(45.h, 1));
  });

  testWidgets(
    'pulled down from its top, it closes',
    (tester) async {
      await _openPremium(tester);
      await tester.drag(
        find.byType(PremiumLandingScreen),
        const Offset(0, 300),
        touchSlopY: 0,
      );
      await tester.pumpAndSettle();
      expect(find.byType(PremiumLandingScreen), findsNothing);
      expect(find.text('home'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'a short pull does not close it',
    (tester) async {
      await _openPremium(tester);
      await tester.drag(
        find.byType(PremiumLandingScreen),
        const Offset(0, 40),
        touchSlopY: 0,
      );
      await tester.pumpAndSettle();
      expect(find.byType(PremiumLandingScreen), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'scrolled down, pulling down scrolls back up first',
    (tester) async {
      await _openPremium(tester);
      await tester.drag(
        find.byType(PremiumLandingScreen),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(PremiumLandingScreen),
        const Offset(0, 150),
        touchSlopY: 0,
      );
      await tester.pumpAndSettle();
      expect(find.byType(PremiumLandingScreen), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
