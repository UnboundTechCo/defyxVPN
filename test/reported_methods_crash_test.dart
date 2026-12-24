// A crash report of a failed connect names no plan or seller.

import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_connection_flow.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/method_sections_fixtures.dart';

class _Bridge implements VpnBridge {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Alerts implements AlertService {
  @override
  dynamic noSuchMethod(Invocation invocation) {}
}

class _CrashReports implements CrashReportingService {
  final methods = <(String?, String?)>[];

  @override
  Future<void> recordVpnError(
    dynamic exception,
    StackTrace? stack, {
    String? vpnState,
    String? server,
    String? protocol,
    String? connectionMethod,
  }) async => methods.add((server, connectionMethod));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a failed connect of a plan is reported as premium', () async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('com.defyx.vpn_events'),
          MockStreamHandler.inline(onListen: (_, _) {}),
        );
    final (container, _) = await startSettingsNotifier(
      FakeSecureStorage(),
      flowline: [
        {'label': 'Gold DE', 'isPremium': true, 'enabled': true},
        {'label': 'Warp', 'enabled': true},
      ],
    );
    final crashes = _CrashReports();
    final vpn = VpnContext(
      bridge: _Bridge(),
      alertService: _Alerts(),
      crashReportingService: crashes,
    )..container = container;
    addTearDown(pumpEventQueue);
    container.read(groupStateProvider.notifier).setGroupName('Gold DE');

    await VpnConnectionFlow(vpn, VpnTunnelManager(vpn)).onConnectFailed();

    expect(crashes.methods, [('premium', 'premium,Warp')]);
  });
}
