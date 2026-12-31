import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_clipboard.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_import.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';

void main() {
  late ProviderContainer container;
  late SplitTunnelNotifier notifier;
  late FakeSecureStorage storage;

  setUp(() {
    storage = FakeSecureStorage();
    container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    notifier = container.read(splitTunnelProvider.notifier);
  });

  test('missing boolean updates packages but keeps the current mode', () async {
    await notifier.setMode(SplitTunnelMode.onlySelected);

    final selection = SplitTunnelSelectionClipboard.parseLegacy(
      'com.example.one\ncom.example.two',
    )!;
    await notifier.importSelection(
      SplitTunnelSelectionImport(
        apps: ['com.example.one', 'com.example.two'],
        mode: selection.mode,
        hasAppsSection: true,
      ),
    );

    final config = container.read(splitTunnelProvider);
    expect(config.apps, ['com.example.one', 'com.example.two']);
    expect(config.mode, SplitTunnelMode.onlySelected);
  });

  test('tagged generic rules replace their category and update mode', () async {
    await notifier.setMode(SplitTunnelMode.off);
    await notifier.addRule(SplitTunnelRuleType.domain, 'old.example');
    await notifier.addRule(SplitTunnelRuleType.geoip, 'ir');

    await notifier.importSelection(
      SplitTunnelSelectionImport(
        domain: ['new.example'],
        geoip: ['8.8.8.8'],
        mode: SplitTunnelMode.excludeSelected,
        hasDomainSection: true,
        hasGeoipSection: true,
      ),
    );

    final config = container.read(splitTunnelProvider);
    expect(config.rules.map((rule) => rule.label), [
      'domain:new.example',
      'geoip:8.8.8.8',
    ]);
    expect(config.mode, SplitTunnelMode.excludeSelected);
  });

  test('empty tagged category clears existing category', () {
    final config = const SplitTunnelConfig(
      rules: [
        SplitTunnelRule(type: SplitTunnelRuleType.domain, value: 'old.example'),
      ],
      apps: ['com.example.old'],
    );
    final next = applySplitTunnelSelection(
      config,
      const SplitTunnelSelectionImport(
        hasDomainSection: true,
        hasAppsSection: true,
      ),
      apps: [],
    );

    expect(next.rules, isEmpty);
    expect(next.apps, isEmpty);
  });

  test(
    'present app section clears current apps when no package is installed',
    () {
      const config = SplitTunnelConfig(
        mode: SplitTunnelMode.off,
        rules: [],
        apps: ['com.example.old'],
      );
      final next = applySplitTunnelSelection(
        config,
        const SplitTunnelSelectionImport(apps: [], hasAppsSection: true),
        apps: const [],
      );

      expect(next.apps, isEmpty);
      expect(next.rules, isEmpty);
      expect(next.mode, SplitTunnelMode.off);
    },
  );

  test('failed storage write is ignored', () async {
    await notifier.setMode(SplitTunnelMode.onlySelected);
    storage.failWrites = true;

    await notifier.importSelection(
      const SplitTunnelSelectionImport(
        apps: ['com.example.new'],
        hasAppsSection: true,
      ),
    );

    final config = container.read(splitTunnelProvider);
    expect(config.apps, ['com.example.new']);
    expect(config.mode, SplitTunnelMode.onlySelected);
  });
}
