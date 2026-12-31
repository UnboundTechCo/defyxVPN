// The active plans on the account page: what each shows, and what is said
// while they load, when there are none and when their usage can't be read.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_loading.dart';
import 'package:defyx_vpn/features/premium/application/account_plans_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/domain/account_plan.dart';
import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/active_plan_card.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_logged_in.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/marketplace_fakes.dart';
import 'helpers/premium_page_harness.dart';

class _Loading extends FlowlineLoading {
  @override
  bool build() => true;
}

final _gold = AccountPlan(
  key: '42',
  name: 'Gold 3M',
  subscriptionId: 42,
  expiresAt: DateTime(2099, 3, 3),
  locations: 2,
);
const _fast = AccountPlan(key: '43', name: 'Fast 1M', subscriptionId: 43);

void main() {
  late List<int> asked;

  /// The account page with [plans]; [usage] answers for each plan's id.
  Future<AppLocalizations> open(
    WidgetTester tester,
    List<AccountPlan>? plans, {
    bool loading = false,
    String language = 'en',
    SubscriptionUsageResponse Function(int id)? usage,
  }) async {
    asked = [];
    await pumpPremiumPage(
      tester,
      Consumer(
        builder: (_, ref, _) =>
            PremiumLoggedIn(ref: ref, email: 'user@example.com'),
      ),
      locale: Locale(language),
      overrides: [
        accountPlansProvider.overrideWithValue(plans),
        if (loading) flowlineLoadingProvider.overrideWith(_Loading.new),
        planUsageProvider.overrideWith((ref, id) async {
          asked.add(id);
          return usage?.call(id) ??
              SubscriptionUsageResponse.fromJson({
                ...marketplaceUsageJson,
                'devices': 5,
              });
        }),
      ],
    );
    await tester.pump();
    return AppLocalizations.of(tester.element(find.byType(PremiumLoggedIn)));
  }

  List<double?> bars(WidgetTester tester) => [
    for (final bar in tester.widgetList<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    ))
      bar.value,
  ];

  testWidgets('a plan shows its end, devices, locations and what is left', (
    tester,
  ) async {
    await open(tester, [_gold]);

    expect(find.text('Gold 3M'), findsOneWidget);
    expect(find.text('Valid until Mar 3, 2099'), findsOneWidget);
    expect(find.text('5 devices · 2 locations'), findsOneWidget);
    expect(find.text('99 / 300 GB'), findsOneWidget);
    expect(find.text('3 / 60 Days'), findsOneWidget);
    final [data, time] = bars(tester);
    expect(data, closeTo(0.33, 0.001));
    expect(time, closeTo(0.05, 0.001));
  });

  for (final language in ['en', 'fa', 'ru', 'zh']) {
    testWidgets('it fits with large text on a small phone, $language', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, [_gold, _fast], language: language);
      expect(find.byType(ActivePlanCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('several plans each show their own usage', (tester) async {
    await open(tester, [_gold, _fast]);
    expect(find.text('Fast 1M'), findsOneWidget);
    expect(asked, [42, 43]);
  });

  testWidgets(
    'usage that fails to load leaves the date, and Retry asks again',
    (tester) async {
      var works = false;
      final l10n = await open(
        tester,
        [_gold],
        usage: (_) => works
            ? SubscriptionUsageResponse.fromJson(marketplaceUsageJson)
            : throw Exception('offline'),
      );
      expect(find.text('Valid until Mar 3, 2099'), findsOneWidget);
      expect(find.text('2 locations'), findsOneWidget);
      expect(find.text(l10n.marketplaceInfoUsageError), findsOneWidget);

      works = true;
      await tester.tap(find.text(l10n.marketplaceInfoRetry.toUpperCase()));
      await tester.pumpAndSettle();
      expect(find.text('99 / 300 GB'), findsOneWidget);
      expect(find.text(l10n.marketplaceInfoUsageError), findsNothing);
    },
  );

  testWidgets('without a plan it says so, and leads to the plans', (
    tester,
  ) async {
    final l10n = await open(tester, []);
    expect(find.text(l10n.accountNoActivePlan), findsOneWidget);
    await tester.tap(find.text(l10n.accountSeePlans.toUpperCase()));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PremiumLoggedIn)),
    );
    expect(container.read(premiumTabProvider), PremiumTab.plans);
  });

  testWidgets('a plan that has ended is not shown', (tester) async {
    final l10n = await open(tester, [
      AccountPlan(key: '1', name: 'Old 1M', expiresAt: DateTime(2026)),
    ]);
    expect(find.text('Old 1M'), findsNothing);
    expect(find.text(l10n.accountNoActivePlan), findsOneWidget);
  });

  testWidgets('in Persian the date has the digits of the rest', (tester) async {
    await open(tester, [_gold], language: 'fa');
    expect(find.text('تا 3 مارس 2099 اعتبار داره'), findsOneWidget);
  });

  testWidgets('it never says there is no plan before it knows', (tester) async {
    final l10n = await open(tester, [], loading: true);
    expect(find.text(l10n.accountNoActivePlan), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await open(tester, null);
    expect(find.text(l10n.accountNoActivePlan), findsNothing);
  });

  testWidgets('on TV the remote reaches a plan, and OK asks again', (
    tester,
  ) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    await open(tester, [_gold, _fast]);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    asked.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(asked, [42]);
  });
}
