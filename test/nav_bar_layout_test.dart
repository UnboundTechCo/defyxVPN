// The nav bar and its five tabs on every kind of screen the app runs on,
// with the design size the app picks for each and each tab selected: it
// stays on the screen and inside the safe area, keeps clear of the info
// button and gives every icon tab a slot wider than its icon, in English
// and in Persian (where it keeps its left-to-right order). With VPN
// selected it is the pill; with any other tab it is a fifth equal slot.
import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/nav_bar_harness.dart';

const _screens = <(String, Size, EdgeInsets)>[
  ('small phone', Size(320, 568), EdgeInsets.zero),
  ('phone', Size(360, 780), EdgeInsets.zero),
  ('design phone', Size(393, 852), EdgeInsets.zero),
  ('large phone', Size(430, 932), EdgeInsets.zero),
  ('phone in landscape', Size(844, 390), EdgeInsets.symmetric(horizontal: 47)),
  // Scaled as a phone, but the notch takes width the scale counts on.
  ('narrow landscape', Size(600, 360), EdgeInsets.symmetric(horizontal: 40)),
  ('small tablet', Size(601, 962), EdgeInsets.zero),
  ('tablet', Size(768, 1024), EdgeInsets.zero),
  ('large tablet', Size(1024, 768), EdgeInsets.zero),
  ('tv', Size(960, 540), EdgeInsets.zero),
  ('desktop', Size(1440, 900), EdgeInsets.zero),
];

const _selected = <(AppScreen, DefyxVPNRoutes)>[
  (AppScreen.home, DefyxVPNRoutes.main),
  (AppScreen.settings, DefyxVPNRoutes.settings),
  (AppScreen.insights, DefyxVPNRoutes.insights),
  (AppScreen.speedTest, DefyxVPNRoutes.speedTest),
  (AppScreen.premium, DefyxVPNRoutes.premium),
];

Finder _tab(AppScreen screen) => find.byWidgetPredicate(
  (widget) => widget is DefyxNavItem && widget.screen == screen,
);

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  for (final (name, size, insets) in _screens) {
    for (final language in ['en', 'fa']) {
      for (final (selected, route) in _selected) {
        testWidgets('fits a $name ($language, ${selected.name} selected)', (
          tester,
        ) async {
          TvSupport.debugIsTv = name == 'tv';
          addTearDown(() => TvSupport.debugIsTv = false);
          await pumpNavBar(
            tester,
            size: size,
            designSize: appDesignSize(size),
            at: route,
            language: language,
            insets: insets,
          );
          _expectFits(
            tester,
            size,
            insets,
            vpnSelected: selected == AppScreen.home,
          );
        });
      }
    }
  }

  testWidgets('as designed on a 393-wide phone: 24 | 264 bar | 15 | info', (
    tester,
  ) async {
    const size = Size(393, 852);
    await pumpNavBar(tester, size: size, designSize: appDesignSize(size));

    final vpn = tester.getRect(_tab(AppScreen.home));
    final premium = tester.getRect(_tab(AppScreen.premium));
    final info = tester.getRect(find.byType(NavInfoButton));
    expect(NavBarMetrics.barWidth, 264);
    expect(vpn.left - NavBarMetrics.barPadding, moreOrLessEquals(24));
    expect(premium.right + NavBarMetrics.barPadding, moreOrLessEquals(288));
    expect(premium.width, moreOrLessEquals(NavBarMetrics.iconSlotWidth));
    expect(info.left, moreOrLessEquals(303));
    expect(info.right, moreOrLessEquals(369));
  });

  testWidgets('the Insights tab opens Insights and shows it selected', (
    tester,
  ) async {
    const size = Size(393, 852);
    final router = await pumpNavBar(
      tester,
      size: size,
      designSize: appDesignSize(size),
    );

    await tester.tap(_tab(AppScreen.insights));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      DefyxVPNRoutes.insights.route,
    );
    final insights = tester.widget<DefyxNavItem>(_tab(AppScreen.insights));
    expect(insights.isSelected, isTrue);
    final vpn = tester.widget<DefyxNavItem>(_tab(AppScreen.home));
    expect(vpn.isSelected, isFalse);
  });
}

void _expectFits(
  WidgetTester tester,
  Size size,
  EdgeInsets insets, {
  required bool vpnSelected,
}) {
  final tabs = find.byType(DefyxNavItem);
  expect(tabs, findsNWidgets(NavBarMetrics.iconTabs + 1));
  final rects = [
    for (var i = 0; i < NavBarMetrics.iconTabs + 1; i++)
      tester.getRect(tabs.at(i)),
  ];
  final info = tester.getRect(find.byType(NavInfoButton));
  const eps = 0.01;

  // VPN on the left, then the icon tabs in order, side by side.
  expect(rects.first.left, greaterThanOrEqualTo(insets.left - eps));
  for (var i = 1; i < rects.length; i++) {
    expect(rects[i].left, greaterThanOrEqualTo(rects[i - 1].right - eps));
  }
  // Clear of the info button, which stays on the screen.
  expect(
    info.left - rects.last.right,
    greaterThanOrEqualTo(
      (NavBarMetrics.barPadding + NavBarMetrics.barToInfoButtonGap).w - eps,
    ),
  );
  expect(info.right, lessThanOrEqualTo(size.width - insets.right + eps));
  // No tab's pill or circle reaches the info button either: at least the
  // bar's own padding stays between them.
  final faces = find.descendant(of: tabs, matching: find.byType(TvFocusable));
  for (var i = 0; i < NavBarMetrics.iconTabs + 1; i++) {
    expect(
      info.left - tester.getRect(faces.at(i)).right,
      greaterThanOrEqualTo(NavBarMetrics.barPadding.w - eps),
    );
  }
  // Equal icon slots, each wider than its 20-wide icon; the VPN tab is
  // one of them too unless it is selected.
  final slot = rects[1].width;
  for (final rect in rects.skip(vpnSelected ? 2 : 0)) {
    expect(rect.width, moreOrLessEquals(slot, epsilon: eps));
  }
  expect(slot, greaterThan(24.w));
}
