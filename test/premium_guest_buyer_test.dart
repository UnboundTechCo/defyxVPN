// Pay Now while signed out: it signs in to the device's guest account first,
// then buys. Without that sign-in nothing is bought, and it is counted.
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/data/dtos/login_response_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_details.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/premium_page_harness.dart';
import 'helpers/recorded_analytics.dart';
import 'helpers/selling_premium_api.dart';
import 'helpers/test_device.dart';

const _plan = PlansResponse(
  id: 7,
  name: 'Three months',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 40,
  price: 10,
  internationalPriceMultiplier: 1.5,
);

const _timezone = MethodChannel('flutter_timezone');

/// Signs guests in too, and notes their devices.
class _GuestApi extends SellingPremiumApi {
  final guests = <String>[];

  /// What the server answers instead of signing in.
  ApiException? guestRefusal;

  Future<LoginResponse> _signIn(String id) async {
    guests.add(id);
    final refused = guestRefusal;
    if (refused != null) throw refused;
    return const LoginResponse(accessToken: 'guest-token');
  }

  @override
  Future<LoginResponse> guestModeLoginApple(String id, {String? deviceName}) =>
      _signIn(id);

  @override
  Future<LoginResponse> guestModeLoginLinux(String id, {String? deviceName}) =>
      _signIn(id);
}

void main() {
  late _GuestApi api;
  late FakeSecureStorage storage;
  late RecordedAnalytics analytics;
  late int paid;

  setUp(() {
    api = _GuestApi();
    storage = FakeSecureStorage();
    analytics = RecordedAnalytics();
    paid = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_timezone, (_) async => 'Europe/Berlin');
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_timezone, null),
  );

  /// Opens the plan's page signed out, and taps Pay Now.
  Future<void> pay(WidgetTester tester) async {
    await pumpPremiumPage(
      tester,
      Consumer(
        builder: (_, ref, _) => PremiumPlanDetails(
          plan: _plan,
          ref: ref,
          onPaymentSuccess: () => paid++,
          onBack: () {},
        ),
      ),
      overrides: [
        authProvider.overrideWith(AuthNotifier.new),
        secureStorageProvider.overrideWithValue(storage),
        premiumApiServiceProvider.overrideWith(
          () => SellingPremiumApiNotifier(api),
        ),
        premiumEventsProvider.overrideWithValue(PremiumEvents(analytics)),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay Now'));
    // A toast comes a frame after what it tells of.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Lets the toast go.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  bool canPay(WidgetTester tester) {
    final button = tester.widget<AppButton>(find.byType(AppButton));
    return !button.isDisabled && !button.isLoading;
  }

  testWidgets('signs in to the guest account, then buys', (tester) async {
    useDeviceId('this-device');
    await pay(tester);
    await settle(tester);
    expect(api.guests, ['this-device']);
    expect(storage.values[premiumTokenKey], 'guest-token');
    expect(api.bought, [(7, null)]);
    expect(paid, 1);
    expect(analytics.events, [
      'premium_pay_started {months: 3}',
      'premium_paid {months: 3}',
    ]);
  });

  testWidgets('a refused sign-in says why, and buys nothing', (tester) async {
    useDeviceId('this-device');
    api.guestRefusal = const ApiException('Too many devices.', statusCode: 429);
    await pay(tester);
    expect(find.text('Too many devices.'), findsOneWidget);
    await settle(tester);
    expect(storage.values, isEmpty);
    expect(api.bought, isEmpty);
    expect(paid, 0);
    expect(canPay(tester), isTrue);
    expect(analytics.events, [
      'premium_pay_started {months: 3}',
      'premium_pay_failed {months: 3, reason: sign_in}',
    ]);
  });

  testWidgets('a device without an ID cannot sign in', (tester) async {
    useDeviceId(null);
    await pay(tester);
    await settle(tester);
    expect(api.guests, isEmpty);
    expect(api.bought, isEmpty);
    expect(canPay(tester), isTrue);
    expect(
      analytics.events.last,
      'premium_pay_failed {months: 3, reason: sign_in}',
    );
  });
}
