// A build that hides the Defyx Assistant, stories and Insights (the release
// branch) shows no entry point for them and does no work in the background.

import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/nav_bar_harness.dart';
import 'helpers/premium_landing_harness.dart';

const _tip = Hint(message: 'Use split tunnel for one app.', campaign: 'c1');

final _overrides = [
  selectedHintsProvider.overrideWith((ref) async => [_tip]),
];

void main() {
  setUp(AppFeatures.debugDisableAll);
  tearDown(AppFeatures.debugReset);

  test('the assistant, stories and Insights are hidden', () {
    expect(AppFeatures.assistant, isFalse);
    expect(AppFeatures.stories, isFalse);
    expect(AppFeatures.insights, isFalse);
  });

  test('no assistant button and no Insights history', () {
    expect(NavBarMetrics.hasAssistantButton, isFalse);
    final container = ProviderContainer(overrides: _overrides);
    addTearDown(container.dispose);
    expect(container.read(insightsHistoryEnabledProvider), isFalse);
  });

  test('a waiting story does not ring the info button', () async {
    final container = ProviderContainer(overrides: _overrides);
    addTearDown(container.dispose);
    expect(container.read(hasUnseenStoryProvider), isFalse);
    expect(container.exists(storiesProvider), isFalse);
  });

  for (final language in ['en', 'fa']) {
    testWidgets('the nav bar has no Insights tab ($language)', (tester) async {
      await pumpNavBar(
        tester,
        size: const Size(393, 852),
        designSize: const Size(393, 852),
        language: language,
        overrides: _overrides,
      );
      await tester.pump();
      expect(find.byType(DefyxNavItem), findsNWidgets(4));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is DefyxNavItem && widget.screen == AppScreen.insights,
        ),
        findsNothing,
      );
      expect(find.byType(StoryRing), findsNothing);
    });
  }

  testWidgets('Premium lists neither the assistant nor Insights', (
    tester,
  ) async {
    await pumpPremium(
      tester,
      premiumRouter(DefyxVPNRoutes.premium.route),
      loggedIn: false,
    );
    expect(find.text('AI SUPPORT ASSISTANT'), findsNothing);
    expect(find.text('SUPPORT TICKETS'), findsNothing);
    expect(find.text('CONNECTION INSIGHTS'), findsNothing);
    expect(find.textContaining('AI assistant'), findsNothing);
    expect(find.textContaining('support from our team'), findsOneWidget);
  });
}
