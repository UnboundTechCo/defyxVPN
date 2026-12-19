import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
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

    test('an old saved list keeps its order inside sections; new methods '
        'go to theirs', () async {
      final notifier = await start(
        saved: [
          _item('B', order: 0),
          _item('P', order: 1, isPremium: true),
          _item('A', order: 2, on: false),
        ],
        flowline: [
          {'label': 'P', 'kind': 'premium', 'enabled': true},
          {
            'label': 'M',
            'kind': 'market',
            'seller': 'NovaNet',
            'enabled': true,
          },
          {
            'label': 'G',
            'kind': 'gift',
            'expireAt': _inDays(5),
            'enabled': true,
          },
          {
            'label': 'I',
            'kind': 'invite',
            'expire_at': _inDays(2),
            'enabled': true,
          },
          {'label': 'A', 'enabled': true},
          {'label': 'B', 'enabled': true},
        ],
      );

      expect(sectionOrder(), ['P', 'M', 'B', 'A', 'I', 'G']);
      // A stays off: the user's switch wins over the flowline's default.
      expect(notifier.getConnectionMethodPattern(), 'P,M,B,I,G');
    });

    test(
      'a plan switch turns its locations off and back on as they were',
      () async {
        final notifier = await start(
          flowline: [
            for (final (label, country) in [
              ('Gold DE', 'DE'),
              ('Gold NL', 'NL'),
            ])
              {
                'label': label,
                'kind': 'premium',
                'planId': 7,
                'planName': 'Gold',
                'country': country,
                'enabled': true,
              },
            {
              'label': 'Gold SOS',
              'kind': 'premium',
              'planId': 7,
              'sos': true,
              'enabled': true,
            },
            {'label': 'Builtin', 'enabled': true},
          ],
        );
        final id = container
            .read(settingsProvider)
            .groups[SettingsGroupId.connectionMethod]!
            .items
            .firstWhere((item) => item.title == 'Gold NL')
            .id;
        notifier.toggleSetting(SettingsGroupId.connectionMethod, id);
        expect(
          notifier.getConnectionMethodPattern(),
          'Gold DE,Gold SOS,Builtin',
        );

        notifier.togglePlan(SettingsGroupId.connectionMethod, '7');
        expect(notifier.getConnectionMethodPattern(), 'Builtin');

        notifier.togglePlan(SettingsGroupId.connectionMethod, '7');
        expect(
          notifier.getConnectionMethodPattern(),
          'Gold DE,Gold SOS,Builtin',
        );
      },
    );

    test(
      'the plan switch can\'t turn off the last methods that are on',
      () async {
        final notifier = await start(
          flowline: [
            {
              'label': 'Gold DE',
              'kind': 'premium',
              'planId': 'g',
              'enabled': true,
            },
            {
              'label': 'Gold NL',
              'kind': 'premium',
              'planId': 'g',
              'enabled': true,
            },
            {'label': 'Builtin', 'enabled': false},
          ],
        );
        notifier.togglePlan(SettingsGroupId.connectionMethod, 'g');
        expect(notifier.getConnectionMethodPattern(), 'Gold DE,Gold NL');
      },
    );
  });
}
