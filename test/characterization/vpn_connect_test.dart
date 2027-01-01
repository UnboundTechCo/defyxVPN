// Characterization: the VPN connect flow, start to connected, through the
// public API and the native channels. Pins it before vpn.dart is split.
// Platform-specific steps are checked for the platform the tests run on.
import 'dart:io';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/settings/application/quality_checks_setting.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/vpn_harness.dart';

/// The call that asks the OS for VPN permission on this platform.
String get _permissionMethod =>
    Platform.isIOS || Platform.isMacOS ? 'connect' : 'grantVpnPermission';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() => h.reset());

  test(
    'start-up saves the settings, sends the timezone, logs the version',
    () async {
      final timezone = h.startupCalls.firstWhere(
        (c) => c.method == 'setTimezone',
      );
      final offset = DateTime.now().timeZoneOffset.inMinutes / 60.0;
      expect(timezone.arguments, {'timezone': offset.toString()});
      expect(Log().getLogs(), contains('[INFO] App Version: 9.9.9+99'));
      expect(h.storage.values.containsKey('app_settings_v2'), isTrue);
    },
  );

  test(
    'connect: loading, permission, startVPN with the settings, analyzing',
    () async {
      h.answers['connect'] = true;
      h.answers['grantVpnPermission'] = true;
      await h.run(() => h.vpn.handleConnectionButton(h.ref));

      expect(h.status, ConnectionStatus.analyzing);
      expect(h.container.read(flowLineProvider).step, 1);
      expect(h.methods, contains(_permissionMethod));
      final methods = h.storage.values[flowLineKey];
      expect(h.lastCall('startVPN').arguments, {
        // The core gets the methods with the analytics consent (off here),
        // which decides whether it sends connection reports, and the link
        // the device is on (the harness reports Wi-Fi).
        'flowLine': '{"methods":$methods,"reports":false,"link":"wifi"}',
        'pattern': 'A,B',
        'deepScan': 'false',
      });
    },
  );

  test(
    'quality checks switched on reach startVPN at the next connect',
    () async {
      h.answers['connect'] = true;
      h.answers['grantVpnPermission'] = true;
      final checks = h.container.read(qualityChecksSettingProvider.notifier);
      await checks.setEnabled(true);
      addTearDown(() => checks.setEnabled(false));

      await h.run(() => h.vpn.handleConnectionButton(h.ref));
      final arguments = h.lastCall('startVPN').arguments as Map;
      expect(arguments['flowLine'], endsWith(',"qualityChecks":true}'));
    },
  );

  test('deep scan switched on reaches startVPN', () async {
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
    final settings = h.container.read(settingsProvider.notifier);
    settings.toggleSetting('traffic_control', 'deep_scan');
    addTearDown(() => settings.toggleSetting('traffic_control', 'deep_scan'));

    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    final arguments = h.lastCall('startVPN').arguments as Map;
    expect(arguments['deepScan'], 'true');
  });

  test('the core gets the methods in the order the user sorted them', () async {
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
    final settings = h.container.read(settingsProvider.notifier);
    final methods = settings.state.groups['connection_method']!.items;
    settings.reorderBlocks(
      'connection_method',
      [
        for (final title in ['A', 'B'])
          [methods.firstWhere((item) => item.title == title).id],
      ],
      0,
      1,
    );
    addTearDown(settings.resetToDefault);

    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    final arguments = h.lastCall('startVPN').arguments as Map;
    expect(arguments['pattern'], 'B,A');
  });

  test('no network: noInternet, and nothing is started', () async {
    h.connectivity = ['none'];
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    expect(h.status, ConnectionStatus.noInternet);
    expect(h.methods, isNot(contains('startVPN')));
  });

  test('permission refused: disconnected, nothing started', () async {
    h.answers['connect'] = false;
    h.answers['grantVpnPermission'] = false;
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    expect(h.status, ConnectionStatus.disconnected);
    expect(h.methods, isNot(contains('startVPN')));
  });

  test('startVPN failing: error and a log line', () async {
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
    h.answers['startVPN'] = Exception('engine down');
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    expect(h.status, ConnectionStatus.error);
    expect(Log().getLogs(), contains('[ERROR] Failed to start VPN:'));
  });

  test(
    '"VPN connected" while analyzing: tunnel, connected, ping, flowline',
    () async {
      h.answers['startTunnel'] = true;
      h.answers['connect'] = true;
      h.answers['calculatePing'] = 42;
      h.setStatus(ConnectionStatus.analyzing);
      h.emit('Data: VPN connected');
      await h.settle();

      expect(h.status, ConnectionStatus.connected);
      expect(h.container.read(pingProvider), '42');
      expect(h.container.read(pingLoadingProvider), isFalse);
      expect(h.container.read(flagLoadingProvider), isTrue);
      expect(h.flowline.saves, [(offlineMode: false, forceUpdate: false)]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('vpn_enabled'), isTrue);
      if (Platform.isIOS || Platform.isMacOS) {
        expect(h.lastCall('startTunnel').arguments, {
          'mode': isA<String>(),
          'rules': isA<String>(),
          'apps': isA<String>(),
        });
      }
    },
  );

  test('"VPN connected" when no longer analyzing changes nothing', () async {
    h.setStatus(ConnectionStatus.disconnected);
    h.emit('Data: VPN connected');
    await h.settle();
    expect(h.status, ConnectionStatus.disconnected);
    expect(h.flowline.saves, isEmpty);
  });

  test('getVPNStatus follows the native status', () async {
    h.answers['getVpnStatus'] = 'connected';
    h.answers['calculatePing'] = 7;
    await h.vpn.getVPNStatus();
    expect(h.status, ConnectionStatus.connected);
    expect(h.container.read(pingProvider), '7');

    h.answers['getVpnStatus'] = 'disconnected';
    await h.vpn.getVPNStatus();
    expect(h.status, ConnectionStatus.disconnected);
    expect(Log().getLogs(), contains('VPN status: disconnected'));
  });

  test('initVPN: offline flowline, ASN, then online', () async {
    await h.vpn.initVPN();
    await h.settle();
    expect(h.flowline.saves, [
      (offlineMode: true, forceUpdate: false),
      (offlineMode: false, forceUpdate: false),
    ]);
    expect(h.methods, contains('setAsnName'));
  });

  test('initVPN failing skips the ASN and does not throw', () async {
    h.flowline.failSaves = true;
    await h.vpn.initVPN();
    expect(h.methods, isNot(contains('setAsnName')));
  });
}
