import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';

void main() {
  late FakeSecureStorage storage;
  late SplitTunnelNotifier notifier;

  setUp(() {
    storage = FakeSecureStorage();
    final container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    notifier = container.read(splitTunnelProvider.notifier);
  });

  SplitTunnelConfig saved() => SplitTunnelConfig.fromJson(
    jsonDecode(storage.values[SettingsStorageKey.splitTunnel]!)
        as Map<String, dynamic>,
  );

  for (final mode in [SplitTunnelMode.off, SplitTunnelMode.onlySelected]) {
    test('picking a country in ${mode.name} saves the exclude mode', () async {
      await notifier.setMode(mode);

      await notifier.setGeoSite('ir');

      expect(saved().geoSite, 'ir');
      expect(saved().mode, SplitTunnelMode.excludeSelected);
    });
  }

  test('picking none keeps the mode', () async {
    await notifier.setGeoSite('ir');

    await notifier.setGeoSite(null);

    expect(saved().geoSite, isNull);
    expect(saved().mode, SplitTunnelMode.excludeSelected);
  });

  test('another mode can be chosen after picking; the pick stays', () async {
    await notifier.setGeoSite('ir');

    await notifier.setMode(SplitTunnelMode.off);

    expect(saved().geoSite, 'ir');
    expect(saved().mode, SplitTunnelMode.off);
  });
}
