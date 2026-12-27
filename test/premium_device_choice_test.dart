// A plan sold per device asks how many devices it is for before Pay Now, as
// the bot and the Mini App do, and pays for that count. Plans sold whole pay
// as before.
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_details.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_options.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_page_harness.dart';
import 'helpers/recorded_analytics.dart';
import 'helpers/selling_premium_api.dart';

const _whole = PlansResponse(
  id: 7,
  name: 'Three months',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 40,
  price: 10,
  internationalPriceMultiplier: 1.5,
);

DeviceOption _option(int devices, double abroad) => DeviceOption(
  devices: devices,
  dataVolumeGb: devices * 20,
  price: abroad - 1,
  internationalPrice: abroad,
);

PlansResponse _perDevice(List<DeviceOption> options) =>
    _whole.copyWith(devicePricing: DevicePricing(options: options));

final _two = _perDevice([_option(1, 6), _option(2, 9.75)]);

const _timezone = MethodChannel('flutter_timezone');

void main() {
  late SellingPremiumApi api;
  late RecordedAnalytics analytics;
  late int paid;

  setUp(() {
    api = SellingPremiumApi();
    analytics = RecordedAnalytics();
    paid = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_timezone, (_) async => 'Europe/Berlin');
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_timezone, null),
  );

  Future<AppLocalizations> pump(
    WidgetTester tester,
    Widget page, {
    String language = 'en',
  }) async {
    await pumpPremiumPage(
      tester,
      Scaffold(body: page),
      locale: Locale(language),
      overrides: [
        premiumApiServiceProvider.overrideWith(
          () => SellingPremiumApiNotifier(api),
        ),
        premiumEventsProvider.overrideWithValue(PremiumEvents(analytics)),
        plansProvider.overrideWith((ref) async => [_whole, _two]),
      ],
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byWidget(page)));
  }

  Future<AppLocalizations> openDetails(
    WidgetTester tester,
    PlansResponse plan, [
    String language = 'en',
  ]) => pump(
    tester,
    Consumer(
      builder: (_, ref, _) => PremiumPlanDetails(
        plan: plan,
        ref: ref,
        onPaymentSuccess: () => paid++,
        onBack: () {},
      ),
    ),
    language: language,
  );

  AppButton payNow(WidgetTester tester, AppLocalizations l10n) =>
      tester.widget<AppButton>(
        find.byWidgetPredicate((w) => w is AppButton && w.label == l10n.payNow),
      );

  Future<void> pay(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(find.text(l10n.payNow));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  for (final language in ['en', 'fa']) {
    testWidgets('a plan sold per device pays for the count picked, $language', (
      tester,
    ) async {
      final l10n = await openDetails(tester, _two, language);
      expect(find.text(l10n.premiumChooseDevices), findsOneWidget);
      expect(find.text(l10n.creditsPriceRange('6.00', '9.75')), findsOneWidget);
      expect(payNow(tester, l10n).isDisabled, isTrue);

      // The counts read in the language's direction, fewest first.
      final one = tester.getCenter(find.text(l10n.premiumDeviceCount(1)));
      final two = tester.getCenter(find.text(l10n.premiumDeviceCount(2)));
      expect(language == 'fa' ? one.dx > two.dx : one.dx < two.dx, isTrue);
      expect(find.text(l10n.premiumDataVolume('40')), findsOneWidget);

      await tester.tap(find.text(l10n.premiumDeviceCount(2)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.creditsPrice('9.75')), findsOneWidget);
      expect(payNow(tester, l10n).isDisabled, isFalse);

      await pay(tester, l10n);
      expect(api.bought, [(7, 2)]);
      expect(paid, 1);
    });
  }

  testWidgets('a plan sold whole pays for all of it, as before', (
    tester,
  ) async {
    final l10n = await openDetails(tester, _whole);
    expect(find.text(l10n.premiumChooseDevices), findsNothing);
    expect(find.text(l10n.creditsPrice('15.00')), findsOneWidget);
    expect(payNow(tester, l10n).isDisabled, isFalse);

    await pay(tester, l10n);
    expect(api.bought, [(7, null)]);
    expect(analytics.events, [
      'premium_pay_started {months: 3}',
      'premium_paid {months: 3}',
    ]);
  });

  testWidgets('a refused payment is counted as failed', (tester) async {
    api.refusal = const ApiException('Not enough balance.', statusCode: 403);
    final l10n = await openDetails(tester, _whole);
    await pay(tester, l10n);
    expect(paid, 0);
    expect(analytics.events, [
      'premium_pay_started {months: 3}',
      'premium_pay_failed {months: 3, reason: status_403}',
    ]);
  });

  testWidgets('a plan sold for one count needs no choice', (tester) async {
    final l10n = await openDetails(tester, _perDevice([_option(3, 8)]));
    expect(find.text(l10n.premiumChooseDevices), findsNothing);
    expect(find.text(l10n.creditsPrice('8.00')), findsOneWidget);

    await pay(tester, l10n);
    expect(api.bought, [(7, 3)]);
  });

  testWidgets('the list prices a plan sold per device as a range', (
    tester,
  ) async {
    final l10n = await pump(
      tester,
      PremiumPlanSelect(navigateToDetails: () {}),
    );
    expect(find.text(l10n.creditsPrice('15.00')), findsOneWidget);
    expect(find.text(l10n.creditsPriceRange('6.00', '9.75')), findsOneWidget);
  });
}
