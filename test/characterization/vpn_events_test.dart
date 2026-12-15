// Characterization: how the VPN reacts to the native engine's progress and
// crash events, through the event channels. Pins vpn.dart's event handling
// before it moves into its own class.
import 'dart:io';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/logs/application/logs_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_telemetry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/vpn_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() => h.reset());

  Future<void> emit(String message) async {
    h.emit(message);
    await h.settle();
  }

  test('every line is logged, except Firebase data', () async {
    await emit('Data: something new');
    await emit('Data: Firebase {"title":"core_event","count":3}');
    final logs = Log().getLogs();
    expect(logs, contains('Data: something new'));
    expect(logs, isNot(contains('core_event')));
  });

  test('config index sets the step and the logger to connecting', () async {
    await emit('Data: Config index: 3');
    expect(h.container.read(flowLineProvider).step, 3);
    expect(
      h.container.read(loggerStateProvider).status,
      LoggerStatus.connecting,
    );
  });

  test('config numbers set the total steps', () async {
    await emit('Data: Config Numbers: 12');
    expect(h.container.read(flowLineProvider).totalSteps, 12);
  });

  test(
    'config label names the group (upper case) and tells the engine',
    () async {
      await emit('Data: Config label: gold nl');
      expect(h.container.read(groupStateProvider).groupName, 'GOLD NL');
      expect(h.lastCall('setConnectionMethod').arguments, {
        'method': 'gold nl',
      });
    },
  );

  test('a failed group switches the logger to switching method', () async {
    await emit('Data: VPN group failed');
    expect(
      h.container.read(loggerStateProvider).status,
      LoggerStatus.switchingMethod,
    );
  });

  test('"VPN connecting": analyzing, logger loading, VPN marked off', () async {
    await emit('Data: VPN connecting');
    expect(h.status, ConnectionStatus.analyzing);
    expect(h.container.read(loggerStateProvider).status, LoggerStatus.loading);
  });

  test('"VPN failed": error, and the engine is told to disconnect', () async {
    h.setStatus(ConnectionStatus.analyzing);
    await emit('Data: VPN failed');
    expect(h.status, ConnectionStatus.error);
    expect(h.methods, contains('disconnect'));
  });

  test('"VPN stopped" while connected closes the tunnel', () async {
    h.setStatus(ConnectionStatus.connected);
    await emit('Data: VPN stopped');
    expect(h.status, ConnectionStatus.disconnected);
    expect(
      h.methods.contains('disconnect'),
      Platform.isIOS || Platform.isMacOS || Platform.isAndroid,
    );
  });

  test(
    '"VPN stopped" with the kill switch on keeps the tunnel: error',
    () async {
      final settings = h.container.read(settingsProvider.notifier);
      settings.toggleSetting('traffic_control', 'kill_switch');
      addTearDown(
        () => settings.toggleSetting('traffic_control', 'kill_switch'),
      );
      h.setStatus(ConnectionStatus.connected);
      await emit('Data: VPN stopped');
      expect(h.status, ConnectionStatus.error);
      expect(h.methods, isNot(contains('disconnect')));
      expect(
        Log().getLogs(),
        contains('[INFO] Proxy stopped, kill switch keeps the tunnel up'),
      );
    },
  );

  test('"VPN cancelled" after an error keeps the error status', () async {
    h.setStatus(ConnectionStatus.error);
    await emit('Data: VPN cancelled');
    expect(h.status, ConnectionStatus.error);
  });

  test('"VPN cancelled" otherwise disconnects', () async {
    h.setStatus(ConnectionStatus.analyzing);
    await emit('Data: VPN cancelled');
    expect(h.status, ConnectionStatus.disconnected);
  });

  test('"VPN Service Destroyed": stopVPN and disconnected', () async {
    h.setStatus(ConnectionStatus.connected);
    await emit('Android: VPN Service Destroyed');
    expect(h.methods, contains('stopVPN'));
    expect(h.status, ConnectionStatus.disconnected);
  });

  test(
    '"Token expired" signs out and forces a new flowline, once per 5s',
    () async {
      h.storage.values[premiumTokenKey] = 'token';
      h.storage.values[premiumEmailKey] = 'a@b.c';
      final dropped = h.flowline.droppedAccountMethods;
      await emit('Data: Token expired');
      await emit('Data: Token expired');

      expect(h.storage.values.containsKey(premiumTokenKey), isFalse);
      expect(h.storage.values.containsKey(premiumEmailKey), isFalse);
      expect(h.flowline.droppedAccountMethods, dropped + 1);
      expect(h.flowline.saves, [(offlineMode: false, forceUpdate: true)]);
    },
  );

  test('only Android forwards Go crashes; each one is logged', () async {
    // The Apple app and extension leave reports in a shared spool instead.
    expect(h.listensForCrashes, Platform.isAndroid);
    VpnTelemetry(VpnContext()).handleCrashEvent({
      'functionName': 'Connect',
      'errorMessage': 'nil map',
      'recorded': true,
    });
    VpnTelemetry(VpnContext()).handleCrashEvent({});
    final logs = Log().getLogs();
    expect(logs, contains('[CRASH] Go panic in Connect: nil map'));
    expect(logs, contains('[CRASH] Go panic in unknown: unknown'));
  });
}
