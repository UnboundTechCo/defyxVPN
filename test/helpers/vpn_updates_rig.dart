// A VPN on a fake core for the tests of how it handles the core's
// progress messages: the messages are sent through [VpnUpdatesRig.core],
// and [VpnUpdatesRig.startVpn], [VpnUpdatesRig.tunnelGate] and
// [VpnUpdatesRig.pingGate] hold the platform calls back while set.

import 'dart:async';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'container_widget_ref.dart';
import 'fake_flowline_service.dart';
import 'fake_secure_storage.dart';

/// Records the connection events VPN sends, one line each.
class RecordedAnalytics implements FirebaseAnalyticsService {
  final events = <String>[];

  @override
  Future<void> logVpnConnectAttempt(String connectionMethod) async =>
      events.add('vpn_connect_attempt');

  @override
  Future<void> logVpnConnected(
    String connectionMethod,
    String? server,
    int durationSeconds, {
    required String trigger,
  }) async => events.add('vpn_connected trigger=$trigger');

  @override
  Future<void> logVpnConnectionFailed(
    String connectionMethod,
    String? server,
    int durationSeconds, {
    required String reason,
    required String trigger,
  }) async => events.add('vpn_connection_failed $reason trigger=$trigger');

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

const _vpnChannel = MethodChannel('com.defyx.vpn');

class VpnUpdatesRig {
  VpnUpdatesRig._();

  /// The rig for the tests in the calling `main()`, set up and reset
  /// around each of them.
  static VpnUpdatesRig install() {
    TestWidgetsFlutterBinding.ensureInitialized();
    final rig = VpnUpdatesRig._();
    // The macOS tunnel, on every host: the Linux runner would start a
    // desktop tunnel process instead of the mocked startTunnel call.
    setUpAll(() => VpnTunnelManager.platformOverride = 'macos');
    tearDownAll(() => VpnTunnelManager.platformOverride = null);
    setUpAll(rig._setUpAll);
    setUp(rig._setUp);
    tearDown(rig._tearDown);
    return rig;
  }

  late ProviderContainer container;
  late VPN vpn;
  late MockStreamHandlerEventSink core;
  Completer<void>? startVpn;
  Completer<void>? tunnelGate;
  Completer<void>? pingGate;
  var startVpnThrows = false;
  var tunnelFails = false;
  String? tunnelError;
  final analytics = RecordedAnalytics();

  ConnectionStatus status() => container.read(connectionStateProvider).status;

  Future<void> settle() => pumpEventQueue(times: 200);

  Future<void> startConnecting() async {
    unawaited(vpn.handleConnectionButton(ContainerWidgetRef(container)));
    await settle();
    expect(startVpn, isNotNull, reason: 'the core was not started');
  }

  Future<void> _setUpAll() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Defyx',
      packageName: 'de.unboundtech.defyxvpn',
      version: '5.17.4',
      buildNumber: '347',
      buildSignature: '',
    );

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'com.defyx.vpn_events',
      'com.defyx.crash_events',
      'dev.fluttercommunity.plus/charging',
    ]) {
      messenger.setMockStreamHandler(
        EventChannel(name),
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
    }
    messenger.setMockStreamHandler(
      const EventChannel('com.defyx.progress_events'),
      MockStreamHandler.inline(onListen: (_, events) => core = events),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => ['wifi'],
    );
    messenger.setMockMethodCallHandler(_vpnChannel, (call) async {
      switch (call.method) {
        case 'startVPN':
          startVpn = Completer<void>();
          if (startVpnThrows) throw PlatformException(code: 'START');
          await startVpn!.future;
          return null;
        case 'startTunnel':
        case 'isVpnModeEnabled':
          await tunnelGate?.future;
          return call.method == 'startTunnel' && !tunnelFails;
        case 'getLastTunnelError':
          return tunnelError;
        case 'connect':
        case 'grantVpnPermission':
        case 'nextStep':
        case 'previousStep':
        case 'nextConfig':
        case 'previousConfig':
          return true;
        case 'calculatePing':
          await pingGate?.future;
          return '42';
      }
      return null;
    });

    container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(FakeSecureStorage()),
        flowlineServiceProvider.overrideWithValue(FakeFlowlineService()),
      ],
    );
    vpn = VPN(container)..analyticsService = analytics;
    await settle();
  }

  void _setUp() {
    startVpn = null;
    tunnelGate = null;
    pingGate = null;
    startVpnThrows = false;
    tunnelFails = false;
    tunnelError = null;
    container.read(connectionStateProvider.notifier).setDisconnected();
  }

  Future<void> _tearDown() async {
    pingGate?.complete();
    core.success('Data: VPN stopped');
    await settle();
    analytics.events.clear();
  }
}
