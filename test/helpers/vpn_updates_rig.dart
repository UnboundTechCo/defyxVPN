// A VPN on a fake core for the tests of how it handles the core's
// progress messages: the messages are sent through [VpnUpdatesRig.core],
// and [VpnUpdatesRig.startVpn], [VpnUpdatesRig.tunnelGate],
// [VpnUpdatesRig.pingGate] and [VpnUpdatesRig.stopGate] hold the platform
// calls back while set.

import 'dart:async';
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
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
import 'recorded_analytics.dart';

const _vpnChannel = MethodChannel('com.defyx.vpn');

class VpnUpdatesRig {
  VpnUpdatesRig._(this._flowline);

  final List<Map<String, dynamic>> _flowline;

  /// The rig for the tests in the calling `main()`, set up and reset
  /// around each of them. [flowline] holds the methods in the settings.
  static VpnUpdatesRig install({
    List<Map<String, dynamic>> flowline = const [],
  }) {
    TestWidgetsFlutterBinding.ensureInitialized();
    final rig = VpnUpdatesRig._(flowline);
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

  /// What the system says of its VPN.
  late MockStreamHandlerEventSink system;
  Completer<void>? startVpn;
  Completer<void>? tunnelGate;
  Completer<void>? pingGate;
  Completer<void>? stopGate;
  var startVpnThrows = false;
  var tunnelFails = false;
  var tunnelRuns = true;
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
    messenger.setMockStreamHandler(
      const EventChannel('com.defyx.vpn_events'),
      MockStreamHandler.inline(onListen: (_, events) => system = events),
    );
    for (final name in [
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
        case 'stopVPN':
          await stopGate?.future;
          return null;
        case 'isTunnelRunning':
          return tunnelRuns;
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

    final storage = FakeSecureStorage();
    if (_flowline.isNotEmpty) {
      storage.values[flowLineKey] = jsonEncode(_flowline);
    }
    container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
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
    stopGate = null;
    startVpnThrows = false;
    tunnelFails = false;
    tunnelRuns = true;
    tunnelError = null;
    container.read(connectionStateProvider.notifier).setDisconnected();
  }

  Future<void> _tearDown() async {
    pingGate?.complete();
    core.success('Data: VPN stopped');
    await settle();
    analytics.clear();
  }
}
