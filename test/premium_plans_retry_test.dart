// The list of plans when it doesn't load: it says so, and tries again.
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_options.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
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
  late PlansOnDemandApi api;
  late AppLocalizations l10n;

  Future<void> pump(WidgetTester tester, [String language = 'en']) async {
    api = PlansOnDemandApi();
    l10n = lookupAppLocalizations(Locale(language));
    await pumpPremiumPage(
      tester,
      Scaffold(body: PremiumPlanSelect(navigateToDetails: () {})),
      locale: Locale(language),
      overrides: [
        premiumApiServiceProvider.overrideWith(
          () => SellingPremiumApiNotifier(api),
        ),
        pricesInIranProvider.overrideWith((ref) async => false),
      ],
    );
    await tester.pump();
  }

  final spinner = find.byType(CircularProgressIndicator);
  Finder message() => find.text(l10n.premiumPlansLoadFailed);
  AppButton button(WidgetTester tester) =>
      tester.widget<AppButton>(find.byType(AppButton));

  /// Lets an answer reach the page.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  for (final language in ['en', 'fa']) {
    testWidgets('says that they did not load, and tries again, $language', (
      tester,
    ) async {
      await pump(tester, language);
      expect(spinner, findsOneWidget);
      expect(message(), findsNothing);

      api.fail();
      await settle(tester);
      expect(message(), findsOneWidget);
      expect(spinner, findsNothing);
      expect(button(tester).label, l10n.premiumPlansRetry);
      expect(button(tester).isDisabled, isFalse);

      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(api.requests, hasLength(2));
      expect(spinner, findsOneWidget);
      expect(message(), findsNothing);
      expect(button(tester).isDisabled, isTrue);

      api.answer([_plan]);
      await settle(tester);
      expect(find.text(_plan.name), findsOneWidget);
      expect(spinner, findsNothing);
      expect(button(tester).label, l10n.choose);
      expect(button(tester).isDisabled, isTrue);

      await tester.tap(find.text(_plan.name));
      await settle(tester);
      expect(button(tester).isDisabled, isFalse);
    });
  }

  testWidgets('says so again when the next try fails too', (tester) async {
    await pump(tester);
    api.fail();
    await settle(tester);
    await tester.tap(find.byType(AppButton));
    await tester.pump();
    api.fail();
    await settle(tester);
    expect(message(), findsOneWidget);
    expect(button(tester).label, l10n.premiumPlansRetry);
  });

  testWidgets('an answer without any plan is no better', (tester) async {
    await pump(tester);
    api.answer([]);
    await settle(tester);
    expect(message(), findsOneWidget);
    expect(button(tester).label, l10n.premiumPlansRetry);
  });

  testWidgets('plans on the page stay when loading them anew fails', (
    tester,
  ) async {
    await pump(tester);
    api.answer([_plan]);
    await settle(tester);
    await tester.tap(find.text(_plan.name));
    await settle(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(PremiumPlanSelect)),
    ).invalidate(plansProvider);
    await settle(tester);
    expect(api.requests, hasLength(2));
    expect(find.text(_plan.name), findsOneWidget);
    expect(spinner, findsNothing);
    // The chosen plan may be gone, or cost something else, in a moment.
    expect(button(tester).isDisabled, isTrue);

    api.fail();
    await settle(tester);
    expect(find.text(_plan.name), findsOneWidget);
    expect(message(), findsNothing);
    expect(button(tester).label, l10n.choose);
    expect(button(tester).isDisabled, isFalse);
  });
}
