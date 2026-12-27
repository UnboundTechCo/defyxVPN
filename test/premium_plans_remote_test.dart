// The list of plans with a TV remote, when they don't load at first.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/plans_on_demand_api.dart';
import 'helpers/premium_page_harness.dart';
import 'helpers/selling_premium_api.dart';

const _plan = PlansResponse(
  id: 7,
  name: 'Three months',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 40,
  price: 10,
  internationalPriceMultiplier: 1.5,
);

void main() {
  testWidgets('it tries again as often as needed, then chooses a plan', (
    tester,
  ) async {
    TvSupport.debugIsTv = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      TvSupport.debugIsTv = false;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
    });
    final api = PlansOnDemandApi();
    await pumpPremiumPage(
      tester,
      const PremiumScreen(),
      size: const Size(960, 540),
      overrides: [
        premiumTabProvider.overrideWith((ref) => PremiumTab.plans),
        premiumApiServiceProvider.overrideWith(
          () => SellingPremiumApiNotifier(api),
        ),
        pricesInIranProvider.overrideWith((ref) async => false),
      ],
    );
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    /// Goes to the end of the page and presses OK there.
    Future<void> pressLast() async {
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await settle();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await settle();
    }

    await settle();
    for (var tries = 1; tries <= 2; tries++) {
      api.fail();
      await settle();
      expect(find.text('Try again'), findsOneWidget);
      await pressLast();
      expect(api.requests, hasLength(tries + 1));
    }

    api.answer([_plan]);
    await settle();
    await pressLast();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PremiumScreen)),
    );
    expect(container.read(selectedPlanProvider), _plan);
    await pressLast();
    expect(find.text('Pay Now'), findsOneWidget);
  });
}
