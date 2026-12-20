// Auto Reconnect is on by default since core 6.6.9 watches the connection
// only while it is on: older installs, which all saved it off, get it
// turned on once, and a later choice is kept.
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_secure_storage.dart';

void main() {
  late FakeSecureStorage storage;

  Future<SettingsNotifier> start() async {
    final container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(settingsProvider.notifier);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return notifier;
  }

  setUp(() {
    storage = FakeSecureStorage();
    storage.values[flowLineKey] = jsonEncode([
      {'label': 'A', 'enabled': true},
    ]);
  });

  test('a first start has it on', () async {
    expect((await start()).isHealthCheckEnabled(), isTrue);
  });

  test('saved off by an older version, it is turned on once', () async {
    var notifier = await start();
    notifier.toggleSetting('traffic_control', 'health_check');
    await Future<void>.delayed(Duration.zero);
    // As an older version left it: off, and never turned on.
    storage.values.remove(SettingsStorageKey.autoReconnectDefault);

    notifier = await start();
    expect(notifier.isHealthCheckEnabled(), isTrue);

    notifier.toggleSetting('traffic_control', 'health_check');
    await Future<void>.delayed(Duration.zero);
    notifier = await start();
    expect(notifier.isHealthCheckEnabled(), isFalse);
  });

  test('a failing keystore still starts with it on', () async {
    storage.failWrites = true;
    expect((await start()).isHealthCheckEnabled(), isTrue);
  });
}
