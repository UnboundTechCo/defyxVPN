import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/method_sections_fixtures.dart';

// The method-section tests' shared helpers, by the names the tests use.
const _item = methodItem;
const _inDays = inDaysFromNow;

void main() {
  group('SettingsNotifier', () {
    late FakeSecureStorage storage;
    late ProviderContainer container;

    Future<SettingsNotifier> start({
      required List<Map<String, dynamic>> flowline,
      List<SettingsItem>? saved,
    }) async {
      final (started, notifier) = await startSettingsNotifier(
        storage,
        flowline: flowline,
        saved: saved,
      );
      container = started;
      return notifier;
    }

    List<String> sectionOrder() => methodSectionOrder(container);

    setUp(() => storage = FakeSecureStorage());

    test('turning a plan off leaves out all of its methods; back on, they '
        'follow their own switches', () async {
      final notifier = await start(
        flowline: [
          {'label': 'Silver', 'isPremium': true, 'enabled': true},
          {'label': 'Silver sos', 'isPremium': true, 'enabled': true},
          {'label': 'Warp', 'enabled': true},
        ],
      );
      SettingsItem method(String title) => container
          .read(settingsProvider)
          .groups[SettingsGroupId.connectionMethod]!
          .items
          .firstWhere((item) => item.title == title);

      // The plan's own config has its own switch.
      notifier.toggleSetting(
        SettingsGroupId.connectionMethod,
        method('Silver').id,
      );
      expect(notifier.getConnectionMethodPattern(), 'Silver sos,Warp');

      notifier.togglePlan(
        SettingsGroupId.connectionMethod,
        'name:premium:Silver',
      );
      expect(notifier.getConnectionMethodPattern(), 'Warp');

      // While the plan is off, its methods can't be switched.
      notifier.toggleSetting(
        SettingsGroupId.connectionMethod,
        method('Silver').id,
      );
      expect(method('Silver').isEnabled, isFalse);

      notifier.togglePlan(
        SettingsGroupId.connectionMethod,
        'name:premium:Silver',
      );
      expect(notifier.getConnectionMethodPattern(), 'Silver sos,Warp');
    });

    test(
      'a list saved with "Silver" off and its SOS on stays that way',
      () async {
        final notifier = await start(
          saved: [
            _item('Silver', order: 0, isPremium: true, on: false),
            _item('Silver sos', order: 1, isPremium: true),
            _item('Warp', order: 2),
          ],
          flowline: [
            {'label': 'Silver', 'isPremium': true, 'enabled': true},
            {'label': 'Silver sos', 'isPremium': true, 'enabled': true},
            {'label': 'Warp', 'enabled': true},
          ],
        );
        expect(notifier.getConnectionMethodPattern(), 'Silver sos,Warp');
      },
    );

    test('an expired reward is left out and can\'t be switched', () async {
      final notifier = await start(
        flowline: [
          {
            'label': 'Old',
            'kind': 'gift',
            'expireAt': _inDays(-1),
            'enabled': true,
          },
          {'label': 'Builtin', 'enabled': true},
        ],
      );
      expect(notifier.getConnectionMethodPattern(), 'Builtin');

      final old = container
          .read(settingsProvider)
          .groups[SettingsGroupId.connectionMethod]!
          .items
          .firstWhere((item) => item.title == 'Old');
      notifier.toggleSetting(SettingsGroupId.connectionMethod, old.id);
      final after = container
          .read(settingsProvider)
          .groups[SettingsGroupId.connectionMethod]!
          .items
          .firstWhere((item) => item.title == 'Old');
      expect(after.isEnabled, isTrue);
    });

    test(
      'a new location joins a plan found by name, which stays put',
      () async {
        await start(
          saved: [
            _item('Solo', order: 0, isPremium: true),
            _item('Gold DE', order: 1, isPremium: true),
            _item('Gold SOS', order: 2, isPremium: true),
            _item('Warp', order: 3),
          ],
          flowline: [
            {'label': 'Solo', 'isPremium': true, 'enabled': true},
            {'label': 'Gold DE', 'isPremium': true, 'enabled': true},
            {'label': 'Gold NL', 'isPremium': true, 'enabled': true},
            {'label': 'Gold SOS', 'isPremium': true, 'enabled': true},
            {'label': 'Warp', 'enabled': true},
          ],
        );
        expect(sectionOrder(), [
          'Solo',
          'Gold DE',
          'Gold SOS',
          'Gold NL',
          'Warp',
        ]);
        final group = container
            .read(settingsProvider)
            .groups[SettingsGroupId.connectionMethod]!;
        final blocks = MethodLayout.sections(group.items).first.blocks;
        expect(
          [for (final b in blocks) b.key],
          ['Solo', 'plan:name:premium:Gold'],
        );
      },
    );

    test('a new location of a plan joins it instead of moving it', () async {
      Map<String, dynamic> gold(String label) => {
        'label': label,
        'kind': 'premium',
        'planId': 'g',
        'enabled': true,
      };
      await start(
        saved: [
          _item('Solo', order: 0, isPremium: true),
          _item('Gold DE', order: 1, isPremium: true),
          _item('Gold NL', order: 2, isPremium: true),
        ],
        flowline: [
          {'label': 'Solo', 'kind': 'premium', 'enabled': true},
          gold('Gold DE'),
          gold('Gold NL'),
          gold('Gold TR'),
        ],
      );
      expect(sectionOrder(), ['Solo', 'Gold DE', 'Gold NL', 'Gold TR']);
    });
  });
}
