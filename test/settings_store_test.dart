import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/data/settings_store.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';

SettingsGroup _group(String id) => SettingsGroup(
  id: id,
  title: id,
  isDraggable: false,
  items: [
    SettingsItem(id: 'a', title: 'A', isEnabled: true, isAccessible: true),
  ],
);

void main() {
  late FakeSecureStorage storage;
  late SettingsStore store;

  setUp(() {
    storage = FakeSecureStorage();
    store = SettingsStore(storage);
  });

  test('groups round-trip under app_settings_v2', () async {
    await store.saveGroups({'g': _group('g')});
    expect(storage.values.keys, [SettingsStorageKey.appSettings]);

    final loaded = await store.loadGroups();
    expect(loaded!.keys, ['g']);
    expect(loaded['g']!.items.single.title, 'A');
  });

  test('nothing saved or unreadable settings load as null', () async {
    expect(await store.loadGroups(), isNull);
    storage.values[SettingsStorageKey.appSettings] = 'not json';
    expect(await store.loadGroups(), isNull);
  });

  test('readGroup is null when missing and throws when unreadable', () async {
    expect(await store.readGroup('g'), isNull);
    await store.saveGroups({'other': _group('other')});
    expect(await store.readGroup('g'), isNull);
    expect((await store.readGroup('other'))!.id, 'other');

    storage.values[SettingsStorageKey.appSettings] = 'not json';
    expect(store.readGroup('g'), throwsA(anything));
  });

  test('a failing keystore does not throw', () async {
    storage.failWrites = true;
    await store.saveGroups({'g': _group('g')});
    expect(storage.values, isEmpty);
  });

  test('flowline reads from flowLine, empty when missing or bad', () async {
    expect(await store.loadFlowline(), isEmpty);
    storage.values[flowLineKey] = jsonEncode([
      {'label': 'A'},
    ]);
    expect(await store.loadFlowline(), [
      {'label': 'A'},
    ]);
    storage.values[flowLineKey] = '{';
    expect(await store.loadFlowline(), isEmpty);
  });

  test('without storage everything is empty', () async {
    final none = SettingsStore(null);
    expect(await none.loadGroups(), isNull);
    expect(await none.readGroup(SettingsGroupId.connectionMethod), isNull);
    expect(await none.loadFlowline(), isEmpty);
    await none.saveGroups({'g': _group('g')});
  });
}
