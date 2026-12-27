import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_content.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_parts.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_landing_harness.dart';
import 'helpers/recorded_analytics.dart';

final _close = find.byKey(const ValueKey('premium-close'));

Finder _navItem(AppScreen screen) => find.byWidgetPredicate(
  (widget) => widget is DefyxNavItem && widget.screen == screen,
);

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  testWidgets('the crown opens Premium over the screen and its nav bar; '
      'the × closes it back there', (tester) async {
    final router = premiumRouter(DefyxVPNRoutes.main.route);
    await pumpPremium(tester, router, loggedIn: false);

    expect(find.byType(DefyxNavItem), findsNWidgets(5));

    await tester.tap(_navItem(AppScreen.premium));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumLandingScreen), findsOneWidget);
    expect(find.byType(DefyxNavItem), findsNothing);
    expect(find.text('home'), findsNothing);

    await tester.tap(_close);
    await tester.pumpAndSettle();

    expect(find.byType(PremiumLandingScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(DefyxNavItem), findsNWidgets(5));
  });

  testWidgets('it leads with fewer drops, and promises no higher speeds', (
    tester,
  ) async {
    await pumpPremium(
      tester,
      premiumRouter(DefyxVPNRoutes.premium.route),
      loggedIn: false,
    );
    final badges = tester
        .widgetList<PremiumFeatureBadge>(find.byType(PremiumFeatureBadge))
        .map((badge) => badge.label)
        .toList();
    expect(badges, [
      'FEWER DROPS',
      'DEDICATED SERVERS',
      'CHOOSE YOUR LOCATION',
      'SEVERAL DEVICES AT ONCE',
      'AD-FREE',
      'PRIORITY AI SUPPORT',
      'SUPPORT TICKETS',
    ]);
  });

  for (final premium in [false, true]) {
    testWidgets('opening it is counted, has Premium: $premium', (tester) async {
      final analytics = RecordedAnalytics();
      final events = PremiumEvents(analytics);
      await pumpPremium(
        tester,
        premiumRouter(DefyxVPNRoutes.premium.route),
        loggedIn: true,
        premium: premium,
        overrides: [premiumEventsProvider.overrideWithValue(events)],
      );
      expect(analytics.events, [
        'premium_opened {has_premium: ${premium ? 'yes' : 'no'}}',
      ]);
    });
  }

  testWidgets('Insights is not listed as a Premium feature', (tester) async {
    await pumpPremium(
      tester,
      premiumRouter(DefyxVPNRoutes.premium.route),
      loggedIn: false,
    );
    expect(find.text('CONNECTION INSIGHTS'), findsNothing);
    expect(find.text('FREE FOR NOW'), findsNothing);
  });

  testWidgets('the lock is decoded at the size it shows, not 1024 px', (
    tester,
  ) async {
    await pumpPremium(
      tester,
      premiumRouter(DefyxVPNRoutes.premium.route),
      loggedIn: false,
    );
    final lock = tester.widget<Image>(find.byType(Image)).image;
    expect(lock, isA<ResizeImage>());
    expect((lock as ResizeImage).height, lessThan(1024));
  });

  test('the decoded lock height steps by 128 px, up to the picture\'s', () {
    expect(PremiumLandingContent.decodeHeight(1), 128);
    expect(PremiumLandingContent.decodeHeight(256), 256);
    expect(PremiumLandingContent.decodeHeight(300.5), 384);
    expect(PremiumLandingContent.decodeHeight(4000), 1024);
  });

  testWidgets('opened on its own, the × goes Home', (tester) async {
    final router = premiumRouter(DefyxVPNRoutes.premium.route);
    await pumpPremium(tester, router, loggedIn: false);

    await tester.tap(_close);
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      DefyxVPNRoutes.main.route,
    );
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('with Premium the page says it is active', (tester) async {
    await pumpPremium(
      tester,
      premiumRouter(DefyxVPNRoutes.premium.route),
      loggedIn: true,
      premium: true,
    );
    expect(find.text('UNLOCKED'), findsOneWidget);
    expect(find.text('UNLOCK'), findsNothing);
    expect(
      find.textContaining('Your Premium subscription is active.'),
      findsOneWidget,
    );
  });

  for (final (loggedIn, premium, label, tab) in [
    (false, null, 'UNLOCK ACCESS', PremiumTab.plans),
    (true, null, "LET'S EXPLORE", PremiumTab.plans),
    (true, true, 'USER AREA', PremiumTab.account),
  ]) {
    testWidgets('signed ${loggedIn ? 'in' : 'out'}'
        '${premium == true ? ', with Premium' : ''}: $label opens the '
        '${tab.name} tab of the marketplace, without the nav bar', (
      tester,
    ) async {
      final router = premiumRouter(DefyxVPNRoutes.premium.route);
      final container = await pumpPremium(
        tester,
        router,
        loggedIn: loggedIn,
        premium: premium,
      );
      container.read(premiumTabProvider.notifier).state = PremiumTab.wallet;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -1000),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        DefyxVPNRoutes.premiumMarketplace.route,
      );
      expect(container.read(premiumTabProvider), tab);
      expect(find.byType(DefyxNavItem), findsNothing);
    });
  }
}
