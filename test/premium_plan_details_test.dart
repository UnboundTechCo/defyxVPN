// The page of a chosen plan ("What you'll get"): Back returns to the list of
// plans, and waits while a payment is under way.
import 'dart:async';

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/plans_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_back_link.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_details.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_options.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_page_harness.dart';
import 'helpers/recorded_analytics.dart';

const _plan = PlansResponse(
  id: 1,
  name: 'Three months',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 0,
  price: 9,
  internationalPriceMultiplier: 1,
);

/// Never answers, so a payment stays under way.
class _SlowApi extends PremiumApiServiceNotifier {
  @override
  Future<PremiumApiService> build() => Completer<PremiumApiService>().future;
}

final _back = find.descendant(
  of: find.byType(PremiumBackLink),
  matching: find.byType(TvFocusable),
);

Finder _button(String label) =>
    find.byWidgetPredicate((w) => w is AppButton && w.label == label);

void main() {
  late RecordedAnalytics analytics;

  setUp(() => analytics = RecordedAnalytics());

  Future<AppLocalizations> openDetails(
    WidgetTester tester, [
    String language = 'en',
  ]) async {
    await pumpPremiumPage(
      tester,
      // In the app's font: the test font is too wide for the price.
      Builder(
        builder: (context) => Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(
              context,
            ).textTheme.apply(fontFamily: AppTheme.fontFamily),
          ),
          child: const Scaffold(body: PlansScreen()),
        ),
      ),
      locale: Locale(language),
      overrides: [
        plansProvider.overrideWith((ref) async => [_plan]),
        selectedPlanProvider.overrideWith((ref) => _plan),
        premiumApiServiceProvider.overrideWith(_SlowApi.new),
        premiumEventsProvider.overrideWithValue(PremiumEvents(analytics)),
      ],
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(PlansScreen)));
    await tester.tap(_button(l10n.choose));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumPlanDetails), findsOneWidget);
    return l10n;
  }

  testWidgets('going on with a plan is counted', (tester) async {
    await openDetails(tester);
    expect(analytics.events, ['premium_plan_chosen {months: 3}']);
  });

  for (final language in ['en', 'fa']) {
    testWidgets('Back returns to the plans, the plan still chosen, $language', (
      tester,
    ) async {
      final l10n = await openDetails(tester, language);
      final back = tester.getRect(_back);
      final heading = tester.getRect(find.text(l10n.whatYoullGet));
      expect(back.bottom, lessThan(heading.top));
      expect(
        tester.getRect(find.text(_plan.name)).top,
        greaterThanOrEqualTo(heading.bottom),
      );
      if (language == 'fa') {
        expect(back.right, closeTo(heading.right, 1));
      } else {
        expect(back.left, closeTo(heading.left, 1));
      }

      await tester.tap(_back);
      await tester.pumpAndSettle();
      expect(find.byType(PremiumPlanDetails), findsNothing);
      expect(find.byType(PremiumPlanSelect), findsOneWidget);
      expect(
        tester.widget<AppButton>(_button(l10n.choose)).isDisabled,
        isFalse,
      );
    });
  }

  testWidgets('Back waits while a payment is under way', (tester) async {
    final l10n = await openDetails(tester);
    await tester.tap(_button(l10n.payNow));
    await tester.pump();
    expect(tester.widget<AppButton>(_button(l10n.payNow)).isLoading, isTrue);
    expect(tester.widget<TvFocusable>(_back).onTap, isNull);

    await tester.tap(find.text(l10n.back.toUpperCase()));
    await tester.pump();
    expect(find.byType(PremiumPlanDetails), findsOneWidget);
  });
}
