import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBridge implements VpnBridge {
  final calls = <String>[];
  bool tunnelRuns = false;

  @override
  Future<bool> isTunnelRunning() async => tunnelRuns;

  @override
  Future<void> disconnectVpn() async => calls.add('disconnectVpn');

  @override
  Future<void> stopVPN() async => calls.add('stopVPN');

  @override
  Future<String?> getLastTunnelError() async => 'no reply';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAlerts implements AlertService {
  final alerts = <String>[];

  @override
  void error() => alerts.add('error');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCrashReporting implements CrashReportingService {
  final vpnErrors = <(String, String?)>[];

  @override
  Future<void> recordVpnError(
    dynamic exception,
    StackTrace? stack, {
    String? vpnState,
    String? server,
    String? protocol,
    String? connectionMethod,
  }) async => vpnErrors.add(('$exception', vpnState));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeBridge bridge;
  late _FakeAlerts alerts;
  late _FakeCrashReporting crashes;
  late VpnContext vpn;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('com.defyx.vpn_events'),
          MockStreamHandler.inline(onListen: (_, _) {}),
        );
    bridge = _FakeBridge();
    alerts = _FakeAlerts();
    crashes = _FakeCrashReporting();
    vpn = VpnContext(
      bridge: bridge,
      alertService: alerts,
      crashReportingService: crashes,
    );
    vpn.container = ProviderContainer();
    addTearDown(vpn.container.dispose);
    // Let the notifiers' async saves finish before the container goes
    // (teardowns run last-added first).
    addTearDown(pumpEventQueue);
  });

  test('a tunnel that is not created stops the core and reports', () async {
    vpn.setConnectionTotalSteps(4);
    vpn.setConnectionStep(2);

    await VpnTunnelManager(vpn).onTunnelFailed('no privileges');

    expect(bridge.calls, ['stopVPN']);
    expect(vpn.status, ConnectionStatus.error);
    expect(vpn.read(flowLineProvider).step, 0);
    expect(vpn.read(flowLineProvider).totalSteps, 0);
    expect(alerts.alerts, ['error']);
    expect(crashes.vpnErrors, [
      ('Exception: Tunnel not created: no privileges', 'tunnel_failed'),
    ]);
  });

  test('a missing reason is reported as unknown', () async {
    await VpnTunnelManager(vpn).onTunnelFailed(null);
    expect(crashes.vpnErrors.single.$1, endsWith('unknown reason'));
  });

  group('cancel', () {
    tearDown(() => VpnTunnelManager.platformOverride = null);

    // On Apple's platforms "VPN cancelled" closes the tunnel.
    for (final (os, tunnelRuns, call) in [
      ('android', false, 'stopVPN'),
      ('android', true, 'disconnectVpn'),
      ('ios', true, 'stopVPN'),
    ]) {
      test('on $os, with a tunnel up: $tunnelRuns', () async {
        VpnTunnelManager.platformOverride = os;
        bridge.tunnelRuns = tunnelRuns;
        await VpnTunnelManager(vpn).cancel();
        expect(bridge.calls, [call]);
      });
    }
  });

  group('lastError', () {
    tearDown(() => VpnTunnelManager.platformOverride = null);

    for (final (os, reason) in [
      ('ios', 'no reply'),
      ('macos', 'no reply'),
      ('android', null),
    ]) {
      test('on $os', () async {
        VpnTunnelManager.platformOverride = os;
        expect(await VpnTunnelManager(vpn).lastError(), reason);
      });
    }
  });
}
