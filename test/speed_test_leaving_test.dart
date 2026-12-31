// A running test ends when nobody watches it any more: on another page, and
// behind another app. It runs for real against a slow server here.
import 'dart:io';

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_speed_server.dart';

class _Disconnected extends ConnectionStateNotifier {
  @override
  ConnectionState build() => const ConnectionState();
}

class _Page extends Notifier<String> {
  @override
  String build() => DefyxVPNRoutes.speedTest.route;

  void go(String route) => state = route;
}

final _pageProvider = NotifierProvider<_Page, String>(_Page.new);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late FakeSpeedServer server;
  late ProviderContainer container;

  setUpAll(() => HttpOverrides.global = null);

  setUp(() async {
    binding.defaultBinaryMessenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/charging'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
    server = FakeSpeedServer()..slow = true;
    await server.start();
    container = ProviderContainer(
      overrides: [
        connectionStateProvider.overrideWith(_Disconnected.new),
        currentRouteProvider.overrideWith((ref) => ref.watch(_pageProvider)),
        speedTestServerProvider.overrideWithValue(server.baseUrl),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await server.close();
  });

  SpeedTestStep step() => container.read(speedTestProvider).step;

  /// Starts a test and waits until its downloads run.
  Future<void> startDownloading() async {
    container.read(speedTestProvider.notifier).startTest().ignore();
    while (server.downloads.length < 4) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(step(), SpeedTestStep.download);
  }

  /// Takes the app through [states], and back to the front after the test.
  void leaveBy(List<AppLifecycleState> states) {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    states.forEach(binding.handleAppLifecycleStateChanged);
    addTearDown(() {
      final back = [...states.reversed.skip(1), AppLifecycleState.resumed];
      back.forEach(binding.handleAppLifecycleStateChanged);
    });
  }

  test('going to another page stops it within a second', () async {
    await startDownloading();
    container.read(_pageProvider.notifier).go(DefyxVPNRoutes.main.route);

    // Nobody receives a download any more; see FakeSpeedServer.idle.
    await server.idle();
    expect(step(), SpeedTestStep.ready);
    expect(server.uploads, isEmpty);
  });

  test('a page over it stops it too', () async {
    await startDownloading();
    container.read(_pageProvider.notifier).go(DefyxVPNRoutes.premium.route);

    await server.idle();
    expect(step(), SpeedTestStep.ready);
  });

  test('another app in front stops it within a second', () async {
    await startDownloading();
    leaveBy([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);

    await server.idle();
    expect(step(), SpeedTestStep.ready);
    expect(server.uploads, isEmpty);
  });

  test('the notification shade does not stop it', () async {
    await startDownloading();
    leaveBy([AppLifecycleState.inactive]);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(step(), SpeedTestStep.download);
    container.read(speedTestProvider.notifier).stopAndResetTest();
    await server.idle();
  });

  test('the page of a finished test may be left', () async {
    container.read(speedTestProvider);
    container.read(_pageProvider.notifier).go(DefyxVPNRoutes.main.route);
    await pumpEventQueue();
    expect(step(), SpeedTestStep.ready);
    expect(server.requests, isEmpty);
  });
}
