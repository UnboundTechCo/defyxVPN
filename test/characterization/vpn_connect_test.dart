// Characterization: the VPN connect flow, start to connected, through the
// public API and the native channels. Pins it before vpn.dart is split.
// Platform-specific steps are checked for the platform the tests run on.
import 'dart:io';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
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
      await h.run(h.vpn.autoConnect);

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
        // Auto Reconnect is on by default.
        'healthCheck': 'true',
      });
      expect(Log().getLogs(), contains('[INFO] Auto-connect triggered'));
    },
  );

  test('deep scan and auto reconnect switched off reach startVPN', () async {
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
    final settings = h.container.read(settingsProvider.notifier);
    settings.toggleSetting('traffic_control', 'deep_scan');
    settings.toggleSetting('traffic_control', 'health_check');
    addTearDown(() {
      settings.toggleSetting('traffic_control', 'deep_scan');
      settings.toggleSetting('traffic_control', 'health_check');
    });

    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    final arguments = h.lastCall('startVPN').arguments as Map;
    expect(arguments['deepScan'], 'true');
    expect(arguments['healthCheck'], 'false');
  });

  test('auto-connect does nothing unless disconnected', () async {
    h.setStatus(ConnectionStatus.connected);
    await h.vpn.autoConnect();
    expect(h.methods, isEmpty);
    expect(
      Log().getLogs(),
      contains('[INFO] Auto-connect skipped - already connected or connecting'),
    );
  });

  test('no network: noInternet, and nothing is started', () async {
    h.connectivity = ['none'];
    await h.run(h.vpn.autoConnect);
    expect(h.status, ConnectionStatus.noInternet);
    expect(h.methods, isNot(contains('startVPN')));
  });

  test('permission refused: disconnected, nothing started', () async {
    h.answers['connect'] = false;
    h.answers['grantVpnPermission'] = false;
    await h.run(h.vpn.autoConnect);
    expect(h.status, ConnectionStatus.disconnected);
    expect(h.methods, isNot(contains('startVPN')));
  });

  test('startVPN failing: error and a log line', () async {
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
    h.answers['startVPN'] = Exception('engine down');
    await h.run(h.vpn.autoConnect);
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

  test(
    'initVPN: offline flowline, ASN, then online; loading flag reset',
    () async {
      await h.vpn.initVPN();
      await h.settle();
      expect(h.flowline.saves, [
        (offlineMode: true, forceUpdate: false),
        (offlineMode: false, forceUpdate: false),
      ]);
      expect(h.methods, contains('setAsnName'));
      expect(h.container.read(settingsLoadingProvider), isFalse);
    },
  );

  test('initVPN failing still clears the loading flag', () async {
    h.flowline.failSaves = true;
    await h.vpn.initVPN();
    expect(h.container.read(settingsLoadingProvider), isFalse);
    expect(h.methods, isNot(contains('setAsnName')));
  });
}
