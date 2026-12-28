// The steps to Premium go to the usage statistics by name, with a plan's
// months and devices alone.
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/recorded_analytics.dart';

const _plan = PlansResponse(
  id: 7,
  name: 'Premium 3M',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 900,
  price: 2.1,
  internationalPriceMultiplier: 4,
);

void main() {
  late RecordedAnalytics analytics;
  late PremiumEvents events;

  setUp(() {
    analytics = RecordedAnalytics();
    events = PremiumEvents(analytics);
  });

  test('each step is logged once', () {
    events.opened(hasPremium: false);
    events.planChosen(_plan);
    events.payStarted(_plan, 2);
    events.paid(_plan, 2);
    expect(analytics.events, [
      'premium_opened {has_premium: no}',
      'premium_plan_chosen {months: 3}',
      'premium_pay_started {months: 3, devices: 2}',
      'premium_paid {months: 3, devices: 2}',
    ]);
  });

  test('a failed payment says why, without the words of the server', () {
    const tooLow = ApiException('Not enough balance.', statusCode: 403);
    events.signInFailed(_plan, null);
    events.payFailed(_plan, 1, tooLow);
    events.payFailed(_plan, 1, const ApiException('Connection timeout.'));
    expect(analytics.events, [
      'premium_pay_failed {months: 3, reason: sign_in}',
      'premium_pay_failed {months: 3, devices: 1, reason: status_403}',
      'premium_pay_failed {months: 3, devices: 1, reason: no_answer}',
    ]);
  });
}
