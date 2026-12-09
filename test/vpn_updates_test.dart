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
  Future<FlowlineSettings> getFlowlineSettings() =>
      throw UnimplementedError();

  @override
  Future<void> dropAccountMethods() async {}

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() async => null;
}

const _vpnChannel = MethodChannel('com.defyx.vpn');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late VPN vpn;
  late MockStreamHandlerEventSink core;
  Completer<void>? startVpn;
  Completer<void>? tunnelGate;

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
          await startVpn!.future;
          return null;
        case 'startTunnel':
        case 'isVpnModeEnabled':
          await tunnelGate?.future;
          return call.method == 'startTunnel';
        case 'connect':
        case 'grantVpnPermission':
          return true;
        case 'calculatePing':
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
    vpn = VPN(container);
    await settle();
  });

  setUp(() {
    startVpn = null;
    tunnelGate = null;
    container.read(connectionStateProvider.notifier).setDisconnected();
  });

  tearDown(() async {
    core.success('Data: VPN stopped');
    await settle();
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
}
