import 'dart:async';
import 'dart:convert';

import 'package:defyx_vpn/core/data/local/remote/api/flowline_service.dart';
import 'package:defyx_vpn/core/data/local/remote/api/flowline_service_interface.dart';
import 'package:defyx_vpn/core/data/local/remote/api/flowline_settings.dart';
import 'package:defyx_vpn/core/data/local/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/data/local/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/modules/core/log.dart';
import 'package:defyx_vpn/modules/core/vpn.dart';
import 'package:defyx_vpn/shared/providers/connection_state_provider.dart';
import 'package:defyx_vpn/shared/providers/flow_line_provider.dart';
import 'package:defyx_vpn/shared/services/firebase_analytics_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecureStorage implements ISecureStorage {
  final Map<String, String> values = {};

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> writeMap(String key, Map<String, dynamic> map) async =>
      values[key] = jsonEncode(map);

  @override
  Future<Map<String, dynamic>> readMap(String key) async =>
      jsonDecode(values[key] ?? '{}') as Map<String, dynamic>;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _FakeFlowlineService implements IFlowlineService {
  @override
  Future<String> getFlowline() async => '';

  @override
  Future<String> getCachedFlowLine() async => '';

  @override
  Future<String> decodeAndVerifyFlowline(String flowLine) async => flowLine;

  @override
  Future<void> saveFlowline({
    required bool offlineMode,
    String? flowLine,
    bool forceUpdate = false,
  }) async {}

  @override
  Future<FlowlineSettings> getFlowlineSettings() => throw UnimplementedError();

  @override
  Future<void> dropAccountMethods() async {}

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() async => null;
}

/// Records the connection events VPN sends, one line each.
class _RecordedAnalytics implements FirebaseAnalyticsService {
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

/// The connect button's WidgetRef, reading from the test's container.
class _ContainerRef implements WidgetRef {
  _ContainerRef(this._container);

  final ProviderContainer _container;

  @override
  T read<T>(ProviderListenable<T> provider) => _container.read(provider);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _vpnChannel = MethodChannel('com.defyx.vpn');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late VPN vpn;
  late MockStreamHandlerEventSink core;
  Completer<void>? startVpn;
  Completer<void>? tunnelGate;
  Completer<void>? pingGate;
  var startVpnThrows = false;
  var tunnelFails = false;
  final analytics = _RecordedAnalytics();

  ConnectionStatus status() => container.read(connectionStateProvider).status;

  Future<void> settle() => pumpEventQueue(times: 200);

  Future<void> startConnecting() async {
    unawaited(vpn.autoConnect());
    await settle();
    expect(startVpn, isNotNull, reason: 'the core was not started');
  }

  setUpAll(() async {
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
        case 'connect':
        case 'grantVpnPermission':
        case 'nextStep':
          return true;
        case 'calculatePing':
          await pingGate?.future;
          return '42';
      }
      return null;
    });

    container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(_FakeSecureStorage()),
        flowlineServiceProvider.overrideWithValue(_FakeFlowlineService()),
      ],
    );
    vpn = VPN(container)..analyticsService = analytics;
    await settle();
  });

  setUp(() {
    startVpn = null;
    tunnelGate = null;
    pingGate = null;
    startVpnThrows = false;
    tunnelFails = false;
    container.read(connectionStateProvider.notifier).setDisconnected();
  });

  tearDown(() async {
    pingGate?.complete();
    core.success('Data: VPN stopped');
    await settle();
    analytics.events.clear();
  });

  test('connects when the core connects before startVPN returns', () async {
    await startConnecting();
    expect(status(), ConnectionStatus.loading);

    core.success('Data: VPN connected');
    await settle();
    expect(status(), ConnectionStatus.connected);

    startVpn!.complete();
    await settle();
    expect(status(), ConnectionStatus.connected);
  });

  test('connects with no frame drawn while connecting', () async {
    await startConnecting();
    startVpn!.complete();
    await settle();
    expect(status(), ConnectionStatus.analyzing);

    core
      ..success('Data: Config Numbers: 3')
      ..success('Data: Config index: 1')
      ..success('Data: Config label: Built-in')
      ..success('Data: VPN connected');
    await settle();

    expect(status(), ConnectionStatus.connected);
    expect(container.read(flowLineProvider).totalSteps, 3);
  });

  test('a failure before startVPN returns is not covered up', () async {
    await startConnecting();

    core.success('Data: VPN failed');
    await settle();
    expect(status(), ConnectionStatus.error);

    startVpn!.complete();
    await settle();
    expect(status(), ConnectionStatus.error);
  });

  test('a stop during tunnel creation waits for it and disconnects', () async {
    await startConnecting();
    startVpn!.complete();
    await settle();
    tunnelGate = Completer<void>();

    core
      ..success('Data: VPN connected')
      ..success('Data: VPN stopped');
    await settle();
    expect(status(), ConnectionStatus.analyzing);

    tunnelGate!.complete();
    await settle();
    expect(status(), ConnectionStatus.disconnected);
  });

  test('logs every line on arrival and goes on after a bad one', () async {
    final from = Log().position;

    core
      ..success('12:00:00: first')
      ..success('Data: Config index: x')
      ..success('Data: Firebase {"title":"event"}')
      ..success('Data: Config Numbers: 4')
      ..success('12:00:01: last');
    await settle();

    final lines = Log().linesSince(from).lines;
    expect(lines.where((line) => !line.startsWith('[ERROR]')), [
      '12:00:00: first',
      'Data: Config index: x',
      'Data: Config Numbers: 4',
      '12:00:01: last',
    ]);
    expect(
      lines,
      contains(
        '[ERROR] Core message not handled: '
        'FormatException: Invalid radix-10 number (at character 1)',
      ),
    );
    expect(container.read(flowLineProvider).totalSteps, 4);
  });
  group('every attempt ends in one outcome event', () {
    Future<void> connect() async {
      await startConnecting();
      startVpn!.complete();
      core.success('Data: VPN connected');
      await settle();
      expect(status(), ConnectionStatus.connected);
    }

    test('connected, logged before the ping answers', () async {
      pingGate = Completer<void>();
      await connect();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connected trigger=attempt',
      ]);
    });

    test('the core failing', () async {
      await startConnecting();
      core.success('Data: VPN failed');
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed core_failed trigger=attempt',
      ]);
    });

    test('the user stopping it, logged once', () async {
      await startConnecting();
      startVpn!.complete();
      await settle();
      expect(status(), ConnectionStatus.analyzing);

      await vpn.handleConnectionButton(_ContainerRef(container));
      core
        ..success('Data: VPN cancelled')
        ..success('Data: VPN stopped');
      await settle();

      expect(status(), ConnectionStatus.disconnected);
      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed user_stopped trigger=attempt',
      ]);
    });

    test('the app stopping it', () async {
      await startConnecting();
      startVpn!.complete();
      await settle();

      await vpn.disconnectIfRunning(_ContainerRef(container));
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed app_stopped trigger=attempt',
      ]);
    });

    test('the core stopping', () async {
      await startConnecting();
      startVpn!.complete();
      core.success('Data: VPN stopped');
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed stopped trigger=attempt',
      ]);
    });

    test('the core cancelling', () async {
      await startConnecting();
      startVpn!.complete();
      core.success('Data: VPN cancelled');
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed cancelled trigger=attempt',
      ]);
    });

    test('the service being destroyed', () async {
      await startConnecting();
      startVpn!.complete();
      core.success('VPN Service Destroyed');
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed service_destroyed trigger=attempt',
      ]);
    });

    test('the core failing to start', () async {
      startVpnThrows = true;
      await startConnecting();

      expect(status(), ConnectionStatus.error);
      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed start_error trigger=attempt',
      ]);
    });

    test('the tunnel not being created', () async {
      tunnelFails = true;
      await startConnecting();
      startVpn!.complete();
      core.success('Data: VPN connected');
      await settle();

      expect(status(), ConnectionStatus.error);
      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connection_failed tunnel_failed trigger=attempt',
      ]);
    });

    test('a reconnect and a later failure belong to no attempt', () async {
      await connect();
      core
        ..success('Data: VPN connecting')
        ..success('Data: VPN connected')
        ..success('Data: VPN failed');
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connected trigger=attempt',
        'vpn_connected trigger=reconnect',
        'vpn_connection_failed core_failed trigger=reconnect',
      ]);
    });

    test('a switch to the next config', () async {
      await connect();
      expect(await vpn.nextConfig(), isTrue);
      core
        ..success('Data: VPN connecting')
        ..success('Data: VPN connected');
      await settle();

      expect(analytics.events, [
        'vpn_connect_attempt',
        'vpn_connected trigger=attempt',
        'vpn_connected trigger=next_config',
      ]);
    });
  });
}
