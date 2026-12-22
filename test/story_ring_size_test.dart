// With a story waiting, the info button's ring is as tall as the nav bar
// beside it, on every screen, and the circle in it shrinks to fit.
import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/nav_bar_harness.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    for (final size in const [
      Size(393, 852),
      Size(360, 640),
      Size(412, 915),
      Size(320, 568),
    ]) {
      testWidgets('ring height, ${platform.name} $size', (tester) async {
        await pumpNavBar(
          tester,
          size: size,
          designSize: appDesignSize(size),
          overrides: [hasUnseenStoryProvider.overrideWithValue(true)],
        );
        await tester.pump(const Duration(milliseconds: 300));
        final bar = NavBarMetrics.barHeight(platform);
        final ring = tester.getRect(find.byType(StoryRing));
        expect(ring.height, closeTo(bar, 0.01));
        expect(ring.width, closeTo(bar, 0.01));
        final button = tester.getRect(find.byType(NavInfoButton));
        expect(ring.center.dx, closeTo(button.center.dx, 0.01));
        expect(ring.center.dy, closeTo(button.center.dy, 0.01));
        final circle = tester.getSize(
          find.descendant(
            of: find.byType(NavInfoButton),
            matching: find.byType(Container),
          ),
        );
        expect(circle.height, lessThan(ring.height));
        expect(circle.width, circle.height);
        expect(tester.takeException(), isNull);
      }, variant: TargetPlatformVariant.only(platform));
    }
  }
}
