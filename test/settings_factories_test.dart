import 'package:defyx_vpn/features/settings/application/flowline_item_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_config.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_item_factory.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> _ids(List<SettingsItem> items) => [for (final i in items) i.id];

void main() {
  group('FlowlineItemFactory', () {
    test('reads a flowline method map', () {
      final item = FlowlineItemFactory.fromFlow({
        'label': 'Gold',
        'description': 'fast',
        'enabled': true,
        'kind': 'premium',
        'planId': 7,
        'sos': true,
        'features': ['a', '', 3, 'b'],
        'expire_at': '2030-01-01T00:00:00Z',
      }, sortOrder: 2);
      expect(item.id, 'Gold2');
      expect(item.isEnabled, isTrue);
      expect(item.kind, 'premium');
      expect(item.planId, '7');
      expect(item.isSos, isTrue);
      expect(item.features, ['a', 'b']);
      expect(item.expireAt, '2030-01-01T00:00:00Z');
    });

    test('saved id and state win over the flow', () {
      final item = FlowlineItemFactory.fromFlow(
        {'label': 'X', 'enabled': true},
        sortOrder: 0,
        id: 'saved',
        isEnabled: false,
      );
      expect(item.id, 'saved');
      expect(item.isEnabled, isFalse);
    });

    test('numbers flowline entries by position', () {
      final items = FlowlineItemFactory.fromFlowline([
        {'label': 'A'},
        {'label': 'B'},
      ]);
      expect(_ids(items), ['A0', 'B1']);
      expect([for (final i in items) i.sortOrder], [0, 1]);
    });
  });

  group('SettingsItemFactory', () {
    test('getSavedItemState is false when the item is missing', () {
      final saved = [
        SettingsItemFactory.createKillSwitchItem(title: 'k', isEnabled: true),
      ];
      expect(
        SettingsItemFactory.getSavedItemState(saved, SettingsItemId.killSwitch),
        isTrue,
      );
      expect(SettingsItemFactory.getSavedItemState(saved, 'nope'), isFalse);
      expect(SettingsItemFactory.getSavedItemState(null, 'nope'), isFalse);
    });
  });

  group('SettingsGroupFactory', () {
    test('traffic control shows only the rows with titles', () {
      final group = const SettingsGroupFactory(SettingsConfig.defaultConfig)
          .createTrafficControlGroup(
            title: 't',
            splitTunnelTitle: 's',
            splitTunnelSubtitle: 'sub',
            killSwitchTitle: 'k',
          );
      expect(_ids(group.items), [
        SettingsItemId.splitTunnel,
        SettingsItemId.killSwitch,
      ]);
    });

    test('config hides rows and adds custom ones', () {
      final config = SettingsConfig(
        showKillSwitch: false,
        showDestination: true,
        customItems: [
          SettingsItemFactory.createCustomItem(id: 'traffic_x', title: 'x'),
          SettingsItemFactory.createCustomItem(id: 'connection_y', title: 'y'),
        ],
      );
      final factory = SettingsGroupFactory(config);
      final traffic = factory.createTrafficControlGroup(
        title: 't',
        killSwitchTitle: 'k',
      );
      expect(_ids(traffic.items), ['traffic_x']);
      final methods = factory.createConnectionMethodGroup(
        title: 'm',
        connectionItems: const [],
        destinationTitle: 'd',
      );
      expect(_ids(methods.items), [SettingsItemId.destination, 'connection_y']);
    });
  });
}
