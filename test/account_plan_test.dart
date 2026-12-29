// The account's plans, read from its connection methods.
import 'package:defyx_vpn/features/premium/domain/account_plan.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 12, 29);
final _later = DateTime.utc(2027, 3, 3, 12);

SettingsItem _method(
  String title, {
  int order = 0,
  String? kind = 'premium',
  String? planId,
  String? planName,
  String? country,
  bool isSos = false,
  bool isPremium = false,
  DateTime? ends,
}) => SettingsItem(
  id: '$title$order',
  title: title,
  isEnabled: true,
  isAccessible: true,
  sortOrder: order,
  kind: kind,
  planId: planId,
  planName: planName,
  country: country,
  isSos: isSos,
  isPremium: isPremium,
  expireAt: ends?.toIso8601String(),
);

void main() {
  test('a plan is one, however many locations it has; its SOS is none', () {
    final plan = accountPlansOf([
      for (final (order, country) in ['DE', 'NL'].indexed)
        _method(
          'Gold $country',
          order: order,
          planId: '42',
          planName: 'Gold',
          country: country,
          ends: _later,
        ),
      _method(
        'Gold SOS',
        order: 2,
        planId: '42',
        planName: 'Gold',
        country: 'FI',
        isSos: true,
        ends: _later,
      ),
    ]).single;

    expect(plan.name, 'Gold');
    expect(plan.subscriptionId, 42);
    expect(plan.expiresAt, _later.toLocal());
    expect(plan.locations, 2);
  });

  test('bought plans come before rewards, and built-in methods are none', () {
    final plans = accountPlansOf([
      _method('WARP', kind: 'builtin'),
      _method('Trial', order: 1, kind: 'trial', planId: '3', planName: 'Trial'),
      _method('Fast', order: 2, kind: 'market', planId: '2', planName: 'Fast'),
      _method('Gold', order: 3, planId: '1', planName: 'Gold'),
    ]);

    expect([for (final plan in plans) plan.name], ['Gold', 'Fast', 'Trial']);
  });

  test('a plan is active until it ends, and always without an end', () {
    AccountPlan plan(DateTime? ends) =>
        accountPlansOf([_method('Gold', planId: '1', ends: ends)]).single;

    expect(plan(_later).isActiveAt(_now), isTrue);
    expect(plan(_now).isActiveAt(_now), isFalse);
    expect(plan(null).isActiveAt(_now), isTrue);
  });

  test('a bought method without a plan id still counts, without usage', () {
    final plan = accountPlansOf([
      _method('Premium 1M DE', kind: null, isPremium: true),
    ]).single;

    expect(plan.name, 'Premium 1M DE');
    expect(plan.subscriptionId, isNull);
    expect(plan.locations, 0);
  });
}
