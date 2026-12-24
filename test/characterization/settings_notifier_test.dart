// Characterization: SettingsNotifier's persistence, switches and queries,
// through its public API only. Complements method_sections_test (sections,
// merge with the flowline, reordering) before settings_provider.dart is split.
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_secure_storage.dart';

const _flowline = [
  {'label': 'A', 'enabled': true},
  {'label': 'B', 'enabled': true},
  {'label': 'C', 'enabled': true},
];

void main() {
  late FakeSecureStorage storage;

  Future<(ProviderContainer, SettingsNotifier)> start() async {
    final container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(settingsProvider.notifier);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return (container, notifier);
  }

  Map<String, dynamic> saved() =>
      jsonDecode(storage.values[SettingsStorageKey.appSettings]!)
          as Map<String, dynamic>;

  List<String> savedTitles(String groupId) => [
    for (final item in (saved()[groupId]['items'] as List))
      '${item['title']}:${item['isEnabled']}',
  ];

  setUp(() {
    storage = FakeSecureStorage();
    storage.values[flowLineKey] = jsonEncode(_flowline);
  });

  test('storage keys stay the same', () {
    expect(SettingsStorageKey.appSettings, 'app_settings_v2');
    expect(SettingsStorageKey.splitTunnel, 'split_tunnel_v1');
    expect(flowLineKey, 'flowLine');
    expect(SettingsGroupId.connectionMethod, 'connection_method');
    expect(SettingsGroupId.trafficControl, 'traffic_control');
    expect(
      [
        SettingsItemId.destination,
        SettingsItemId.splitTunnel,
        SettingsItemId.killSwitch,
        SettingsItemId.deepScan,
      ],
      ['destination', 'split_tunnel', 'kill_switch', 'deep_scan'],
    );
  });

  test(
    'a first start builds both groups from the flowline and saves them',
    () async {
      final (container, notifier) = await start();
      final state = container.read(settingsProvider);
      expect(
        state.groups.keys,
        containsAll(['connection_method', 'traffic_control']),
      );
      expect(state.groupList.map((g) => g.id), contains('traffic_control'));
      expect(notifier.getPattern(), 'A,B,C');
      expect(notifier.getConnectionMethodPattern(), 'A,B,C');
      expect(notifier.isPremiumCustomer(), isFalse);
      expect(notifier.isDeepScanEnabled(), isFalse);
      expect(notifier.isKillSwitchEnabled(), isFalse);
      expect(savedTitles('connection_method'), ['A:true', 'B:true', 'C:true']);
      expect(savedTitles('traffic_control'), [
        'SPLIT TUNNEL:false',
        'DEEP SCAN:false',
        'KILL SWITCH:false',
      ]);
    },
  );

  test('switches are saved and survive a restart', () async {
    var (_, notifier) = await start();
    notifier.toggleSetting('traffic_control', 'deep_scan');
    notifier.toggleSetting('traffic_control', 'kill_switch');
    final method = notifier.state.groups['connection_method']!.items.firstWhere(
      (item) => item.title == 'B',
    );
    notifier.toggleSetting('connection_method', method.id);
    await Future<void>.delayed(Duration.zero);
    expect(notifier.getPattern(), 'A,C');

    (_, notifier) = await start();
    expect(notifier.isDeepScanEnabled(), isTrue);
    expect(notifier.isKillSwitchEnabled(), isTrue);
    expect(notifier.getPattern(), 'A,C');
  });

  test('a saved Auto Reconnect switch is dropped, the others kept', () async {
    var (_, notifier) = await start();
    notifier.toggleSetting('traffic_control', 'deep_scan');
    await Future<void>.delayed(Duration.zero);
    // As a version that still had the switch left it.
    final groups = saved();
    (groups['traffic_control']['items'] as List).add({
      ...((groups['traffic_control']['items'] as List).first as Map),
      'id': 'health_check',
      'title': 'AUTO RECONNECT',
      'isEnabled': true,
    });
    storage.values[SettingsStorageKey.appSettings] = jsonEncode(groups);

    (_, notifier) = await start();
    expect(
      notifier.state.groups['traffic_control']!.items.map((item) => item.id),
      ['split_tunnel', 'deep_scan', 'kill_switch'],
    );
    expect(notifier.isDeepScanEnabled(), isTrue);
  });

  test('the last method on can\'t be switched off', () async {
    final (_, notifier) = await start();
    final ids = [
      for (final item in notifier.state.groups['connection_method']!.items)
        if (item.itemType != SettingsItemType.navigation) item.id,
    ];
    for (final id in ids) {
      notifier.toggleSetting('connection_method', id);
    }
    expect(notifier.getPattern(), 'C');
    notifier.toggleSetting('unknown_group', ids.first);
    expect(notifier.getPattern(), 'C');
  });

  test(
    'opened sections are saved; a reset keeps them but not the order',
    () async {
      final (_, notifier) = await start();
      notifier.setExpanded('connection_method', 'builtIn', false);
      final group = notifier.state.groups['connection_method']!;
      final methods = group.items
          .where((item) => item.itemType != SettingsItemType.navigation)
          .toList();
      notifier.reorderBlocks(
        'connection_method',
        [
          for (final item in methods) [item.id],
        ],
        0,
        3,
      );
      notifier.toggleSetting('connection_method', methods.first.id);
      expect(notifier.getPattern(), 'B,C');
      await Future<void>.delayed(Duration.zero);
      expect(saved()['connection_method']['expanded'], {'builtIn': false});

      await notifier.resetGroupToDefault('traffic_control');
      expect(notifier.getPattern(), 'B,C');
      await notifier.resetToDefault();
      expect(notifier.getPattern(), 'A,B,C');
      expect(notifier.state.groups['connection_method']!.expanded, {
        'builtIn': false,
      });
    },
  );

  test('a failing keystore keeps the settings in memory', () async {
    storage.failWrites = true;
    final (_, notifier) = await start();
    notifier.toggleSetting('traffic_control', 'deep_scan');
    await notifier.saveState();
    expect(notifier.isDeepScanEnabled(), isTrue);
  });

  test('broken saved settings fall back to the flowline', () async {
    storage.values[SettingsStorageKey.appSettings] = '{not json';
    final (_, notifier) = await start();
    expect(notifier.getPattern(), 'A,B,C');
  });
}
