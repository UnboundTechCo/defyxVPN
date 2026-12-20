// A plan's switch follows its methods: off once all of them are off, and
// back on, it brings them back on.

import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/method_sections_fixtures.dart';

const _plan = 'name:premium:Silver';
const _flowline = [
  {'label': 'Silver', 'isPremium': true, 'enabled': true},
  {'label': 'Silver sos', 'isPremium': true, 'enabled': true},
  {'label': 'Warp', 'enabled': true},
];

void main() {
  test('switching off all of a plan\'s methods switches the plan off; '
      'back on, they are all on again', () async {
    final (container, notifier) = await startSettingsNotifier(
      FakeSecureStorage(),
      flowline: _flowline,
    );
    addTearDown(container.dispose);
    SettingsGroup group() => container
        .read(settingsProvider)
        .groups[SettingsGroupId.connectionMethod]!;
    void toggle(String title) => notifier.toggleSetting(
      SettingsGroupId.connectionMethod,
      group().items.firstWhere((item) => item.title == title).id,
    );

    toggle('Silver');
    expect(group().disabledPlans, isNot(contains(_plan)));
    toggle('Silver sos');
    expect(group().disabledPlans, contains(_plan));
    expect(notifier.getConnectionMethodPattern(), 'Warp');

    notifier.togglePlan(SettingsGroupId.connectionMethod, _plan);
    expect(group().disabledPlans, isNot(contains(_plan)));
    expect(notifier.getConnectionMethodPattern(), 'Silver,Silver sos,Warp');
  });

  test(
    'back on with a method still on, the others keep their switches',
    () async {
      final (container, notifier) = await startSettingsNotifier(
        FakeSecureStorage(),
        flowline: _flowline,
      );
      addTearDown(container.dispose);
      final silver = container
          .read(settingsProvider)
          .groups[SettingsGroupId.connectionMethod]!
          .items
          .firstWhere((item) => item.title == 'Silver');

      notifier.toggleSetting(SettingsGroupId.connectionMethod, silver.id);
      notifier.togglePlan(SettingsGroupId.connectionMethod, _plan);
      notifier.togglePlan(SettingsGroupId.connectionMethod, _plan);

      expect(notifier.getConnectionMethodPattern(), 'Silver sos,Warp');
    },
  );
}
