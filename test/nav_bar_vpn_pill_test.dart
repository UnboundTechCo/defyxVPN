// The VPN pill: the labelled pill while VPN is selected, an icon tab like
// the others while another tab is, so the five share the bar; it eases
// between the two unless the system asks for no motion, and keeps its name
// for screen readers.
import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/nav_bar_harness.dart';

const _design = Size(393, 852);

Finder _tab(AppScreen screen) => find.byWidgetPredicate(
  (widget) => widget is DefyxNavItem && widget.screen == screen,
);

/// The tab's visible part: the pill, or its circle.
Finder _face(AppScreen screen) =>
    find.descendant(of: _tab(screen), matching: find.byType(TvFocusable));

Opacity _labelOpacity(WidgetTester tester) => tester.widget<Opacity>(
  find.ancestor(of: find.text('VPN'), matching: find.byType(Opacity)).first,
);

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  const inner = NavBarMetrics.barWidth - 2 * NavBarMetrics.barPadding;
  const slot = inner / 5;

  for (final (screen, route) in [
    (AppScreen.settings, DefyxVPNRoutes.settings),
    (AppScreen.insights, DefyxVPNRoutes.insights),
    (AppScreen.speedTest, DefyxVPNRoutes.speedTest),
    (AppScreen.premium, DefyxVPNRoutes.premium),
  ]) {
    testWidgets('${screen.name} selected: five equal slots, the circle '
        'inside its own', (tester) async {
      await pumpNavBar(
        tester,
        size: _design,
        designSize: appDesignSize(_design),
        at: route,
      );

      for (final tab in [
        AppScreen.home,
        AppScreen.settings,
        AppScreen.insights,
        AppScreen.speedTest,
        AppScreen.premium,
      ]) {
        expect(tester.getRect(_tab(tab)).width, moreOrLessEquals(slot));
      }
      final slotRect = tester.getRect(_tab(screen));
      final circle = tester.getRect(_face(screen));
      expect(circle.width, moreOrLessEquals(DefyxNavItem.circle));
      expect(circle.left, greaterThanOrEqualTo(slotRect.left));
      expect(circle.right, lessThanOrEqualTo(slotRect.right));
      expect(_labelOpacity(tester).opacity, 0);
    });
  }

  testWidgets('VPN selected: the 85-wide pill with its label', (tester) async {
    await pumpNavBar(tester, size: _design, designSize: appDesignSize(_design));

    expect(
      tester.getRect(_face(AppScreen.home)).width,
      moreOrLessEquals(NavBarMetrics.pillWidth),
    );
    expect(_labelOpacity(tester).opacity, 1);
  });

  testWidgets('the pill folds as another tab opens, and opens again', (
    tester,
  ) async {
    await pumpNavBar(tester, size: _design, designSize: appDesignSize(_design));

    await tester.tap(_tab(AppScreen.insights));
    await tester.pump();
    await tester.pump(NavBarMetrics.pillMotion ~/ 2);
    final halfway = tester.getRect(_tab(AppScreen.home)).width;
    expect(halfway, lessThan(NavBarMetrics.pillWidth));
    expect(halfway, greaterThan(slot));
    await tester.pumpAndSettle();
    expect(tester.getRect(_tab(AppScreen.home)).width, moreOrLessEquals(slot));

    await tester.tap(_tab(AppScreen.home));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_tab(AppScreen.home)).width,
      moreOrLessEquals(NavBarMetrics.pillWidth),
    );
  });

  testWidgets('with reduced motion it folds at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures.allOn;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpNavBar(tester, size: _design, designSize: appDesignSize(_design));

    await tester.tap(_tab(AppScreen.speedTest));
    await tester.pump();
    await tester.pump();
    expect(tester.getRect(_tab(AppScreen.home)).width, moreOrLessEquals(slot));
  });

  testWidgets('folded, the VPN tab is still named VPN', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpNavBar(
      tester,
      size: _design,
      designSize: appDesignSize(_design),
      at: DefyxVPNRoutes.settings,
    );

    expect(find.bySemanticsLabel('VPN'), findsOneWidget);
    semantics.dispose();
  });
}
