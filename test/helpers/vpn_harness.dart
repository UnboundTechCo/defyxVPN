import 'dart:convert';

import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_address.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tray_state_sync.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'container_widget_ref.dart';
import 'fake_flowline_service.dart';
import 'fake_secure_storage.dart';

/// Drives the [VPN] singleton through mocked platform channels. The VPN is
/// set up once per isolate (once per test file), so one harness serves every
/// test in a file; [reset] puts the shared state back between tests.
class VpnHarness {
  VpnHarness._();

  static const vpnChannel = MethodChannel('com.defyx.vpn');
  static const progressChannel = EventChannel('com.defyx.progress_events');
  static const crashChannel = EventChannel('com.defyx.crash_events');
  static const _connectivity = MethodChannel(
    'dev.fluttercommunity.plus/connectivity',
  );

  final storage = FakeSecureStorage();
  final flowline = FakeFlowlineService();
  late final ProviderContainer container;
  late final VPN vpn;

  /// Every call on com.defyx.vpn, in order.
  final calls = <MethodCall>[];

  /// The calls made while the VPN started.
  final startupCalls = <MethodCall>[];

  /// Answers by method name; a function is called with the arguments, and
  /// an [Exception] is thrown as a PlatformException.
  final answers = <String, Object?>{};

  List<String> connectivity = ['wifi'];
  MockStreamHandlerEventSink? _progress;
  MockStreamHandlerEventSink? _crash;

  static Future<VpnHarness> start() async {
    final harness = VpnHarness._();
    await harness._start();
    return harness;
  }

  Future<void> _start() async {
    DesktopTrayStateSync.platformOverride = false;
    DesktopAddress.platformOverride = false;
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Defyx',
      packageName: 'de.unboundtech.defyxvpn',
      version: '9.9.9',
      buildNumber: '99',
      buildSignature: '',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(vpnChannel, _answer);
    messenger.setMockMethodCallHandler(
      _connectivity,
      (call) async => connectivity,
    );
    messenger.setMockStreamHandler(
      progressChannel,
      MockStreamHandler.inline(onListen: (_, sink) => _progress = sink),
    );
    messenger.setMockStreamHandler(
      crashChannel,
      MockStreamHandler.inline(onListen: (_, sink) => _crash = sink),
    );
    for (final silent in [
      'com.defyx.vpn_events',
      'dev.fluttercommunity.plus/charging',
    ]) {
      messenger.setMockStreamHandler(
        EventChannel(silent),
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
    }

    storage.values[flowLineKey] = jsonEncode([
      {'label': 'A', 'enabled': true},
      {'label': 'B', 'enabled': true},
    ]);
    container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        flowlineServiceProvider.overrideWithValue(flowline),
      ],
    );
    vpn = VPN(container);
    await settle();
    startupCalls.addAll(calls);
  }

  Future<Object?> _answer(MethodCall call) async {
    calls.add(call);
    final answer = answers[call.method];
    if (answer is Exception) {
      throw PlatformException(code: 'failed', message: '$answer');
    }
    if (answer is Function) return answer(call.arguments);
    return answer;
  }

  /// Lets channel replies and microtasks run, and draws frames so that
  /// post-frame callbacks fire (tests here run on real time, no tester).
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue();
      frame();
    }
    await pumpEventQueue();
  }

  /// Draws one frame, running the post-frame callbacks registered so far.
  void frame() => WidgetsBinding.instance
    ..handleBeginFrame(Duration.zero)
    ..handleDrawFrame();

  /// Starts [action] and draws a frame before any platform reply arrives,
  /// as on a device, where a frame always comes before the OS answers.
  Future<void> run(Future<void> Function() action) async {
    final done = action();
    frame();
    await done;
    await settle();
  }

  /// A [WidgetRef] for the methods that take one; VPN only reads with it.
  WidgetRef get ref => ContainerWidgetRef(container);

  /// Sends a progress line as the native engine would.
  void emit(String message) => _progress!.success(message);

  /// Sends a Go crash as the native crash channel would.
  void crash(Map<String, Object?> data) => _crash!.success(data);

  bool get listensForCrashes => _crash != null;

  List<String> get methods => [for (final call in calls) call.method];

  MethodCall lastCall(String method) =>
      calls.lastWhere((call) => call.method == method);

  ConnectionStatus get status => container.read(connectionStateProvider).status;

  void setStatus(ConnectionStatus status) {
    final notifier = container.read(connectionStateProvider.notifier);
    notifier.state = ConnectionState(status: status);
  }

  void reset() {
    calls.clear();
    answers.clear();
    answers['isTunnelRunning'] = true; // as after every 'connect'
    flowline.saves.clear();
    flowline.failSaves = false;
    connectivity = ['wifi'];
    setStatus(ConnectionStatus.disconnected);
  }
}
