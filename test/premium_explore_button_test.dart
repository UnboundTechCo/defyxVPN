// The Premium page's button and ×: the white button stays pinned above the
// bottom while the page scrolls, shrinks a little while pressed, keeps its
// arrow at the right in Persian too and works with a TV remote; the × fades
// out as the page scrolls on touch screens, but stays on TV.
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_explore_button.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_landing_harness.dart';

final _close = find.byKey(const ValueKey('premium-close'));
final _button = find.byType(PremiumExploreButton);

/// Short enough that the page scrolls.
const _short = Size(393, 600);

double _closeOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.ancestor(of: _close, matching: find.byType(Opacity)).first,
    )
    .opacity;

Future<void> _scrollBy(WidgetTester tester, double offset) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable))
      .position
      .jumpTo(offset);
  await tester.pump();
}

void main() {
  testWidgets('pinned above the bottom, full width less 24 a side, '
      'while the page scrolls', (tester) async {
    final router = premiumRouter(DefyxVPNRoutes.premium.route);
    await pumpPremium(tester, router, loggedIn: true, size: _short);

    final before = tester.getRect(_button);
    expect(before.left, moreOrLessEquals(24, epsilon: 0.5));
    expect(before.right, moreOrLessEquals(369, epsilon: 0.5));
    expect(
      before.bottom,
      moreOrLessEquals(
        _short.height - PremiumExploreButton.bottomGap,
        epsilon: 0.5,
      ),
    );

    await _scrollBy(tester, 120);
    expect(tester.getRect(_button), before);
  });

  testWidgets('the nav bar\'s height, corners and bottom gap, so it covers '
      'the bar', (tester) async {
    final router = premiumRouter(DefyxVPNRoutes.premium.route);
    await pumpPremium(tester, router, loggedIn: true);
    final pill = tester.widget<Container>(
      find.descendant(of: _button, matching: find.byType(Container)).first,
    );
    final corners = (pill.decoration! as BoxDecoration).borderRadius;
    expect(corners, BorderRadius.circular(100));
    expect(
      tester.getSize(_button).height,
      NavBarMetrics.barHeight(defaultTargetPlatform),
    );
    expect(PremiumExploreButton.bottomGap, NavBarMetrics.bottomPadding);
  });

  testWidgets('the × fades out as the page scrolls, and back at the top', (
    tester,
  ) async {
    final router = premiumRouter(DefyxVPNRoutes.premium.route);
    await pumpPremium(tester, router, loggedIn: true, size: _short);

    expect(_closeOpacity(tester), 1);
    await _scrollBy(tester, 16);
    expect(_closeOpacity(tester), inExclusiveRange(0, 1));
    await _scrollBy(tester, 80);
    expect(_closeOpacity(tester), 0);
    await _scrollBy(tester, 0);
    expect(_closeOpacity(tester), 1);
  });

  testWidgets('on TV the × stays, and the remote reaches the button', (
    tester,
  ) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final router = premiumRouter(DefyxVPNRoutes.premium.route);
    await pumpPremium(tester, router, loggedIn: true, size: _short);

    await _scrollBy(tester, 120);
    expect(
      find.ancestor(of: _close, matching: find.byType(Opacity)),
      findsNothing,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      DefyxVPNRoutes.premiumMarketplace.route,
    );
  });

  testWidgets('shrinks to 0.97 while pressed', (tester) async {
    final router = premiumRouter(DefyxVPNRoutes.premium.route);
    await pumpPremium(tester, router, loggedIn: true);

    double scale() => tester
        .widget<AnimatedScale>(
          find.descendant(of: _button, matching: find.byType(AnimatedScale)),
        )
        .scale;
    final gesture = await tester.startGesture(tester.getCenter(_button));
    await tester.pump();
    expect(scale(), 0.97);
    await gesture.cancel();
    await tester.pump();
    expect(scale(), 1);
  });

  for (final language in ['en', 'fa']) {
    testWidgets('the arrow is at the right, the label centred ($language)', (
      tester,
    ) async {
      final router = premiumRouter(DefyxVPNRoutes.premium.route);
      await pumpPremium(
        tester,
        router,
        loggedIn: true,
        locale: Locale(language),
      );

      final button = tester.getRect(_button);
      final arrow = tester.getRect(
        find.descendant(of: _button, matching: find.byType(SvgPicture)),
      );
      final label = tester.getRect(
        find.descendant(of: _button, matching: find.byType(Text)),
      );
      expect(button.right - arrow.right, moreOrLessEquals(28, epsilon: 0.5));
      expect(label.center.dx, moreOrLessEquals(button.center.dx, epsilon: 1));
    });
  }
}
