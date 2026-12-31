// Characterization: SpeedTestNotifier's state machine through its public API,
// before speed_test_provider.dart is split. The measurements themselves are
// covered by speed_test_calculations_test and speed_test_client_test; here
// every request fails (the test binding answers all HTTP with 400).
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in [
      'com.defyx.vpn_events',
      'dev.fluttercommunity.plus/charging',
    ]) {
      messenger.setMockStreamHandler(
        EventChannel(channel),
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
    }
    container = ProviderContainer(
      overrides: [
        currentRouteProvider.overrideWithValue(DefyxVPNRoutes.speedTest.route),
      ],
    );
    addTearDown(container.dispose);
  });

  SpeedTestNotifier notifier() => container.read(speedTestProvider.notifier);
  SpeedTestState state() => container.read(speedTestProvider);

  test('starts ready, empty and stable', () {
    final s = state();
    expect(s.step, SpeedTestStep.ready);
    expect(s.isConnectionStable, isTrue);
    expect(s.errorType, isNull);
    expect(s.currentSpeed, 0.0);
    expect(s.hadError, isFalse);
    expect(s.testCompleted, isFalse);
    expect(s.result.downloadSpeed, 0.0);
    expect(s.result.ping, 0);
  });

  test('copyWith keeps or clears the error', () {
    const s = SpeedTestState(errorType: SpeedTestErrorType.testFailed);
    expect(s.copyWith().errorType, SpeedTestErrorType.testFailed);
    expect(s.copyWith(clearErrorMessage: true).errorType, isNull);
    expect(
      s.copyWith(errorType: SpeedTestErrorType.connectionUnstable).errorType,
      SpeedTestErrorType.connectionUnstable,
    );
  });

  test('completeTest: back to ready; the error stays only after an error', () {
    final n = notifier();
    n.state = const SpeedTestState(
      step: SpeedTestStep.upload,
      errorType: SpeedTestErrorType.connectionUnstable,
      hadError: true,
    );
    n.completeTest();
    expect(state().step, SpeedTestStep.ready);
    expect(state().errorType, SpeedTestErrorType.connectionUnstable);
    expect(state().hadError, isFalse);

    n.completeTest();
    expect(state().errorType, isNull);
  });

  test(
    'startTest shows loading at once; stop resets and the run goes quiet',
    () async {
      final n = notifier();
      final run = n.startTest();
      expect(state().step, SpeedTestStep.loading);
      n.stopAndResetTest();
      expect(state().step, SpeedTestStep.ready);
      await run;
      expect(state().step, SpeedTestStep.ready);
      expect(state().hadError, isFalse);
      expect(state().errorType, isNull);
    },
  );

  test('the VPN starting to change state stops it', () async {
    final n = notifier();
    final run = n.startTest();
    container.read(connectionStateProvider.notifier).setAnalyzing();
    expect(state().step, SpeedTestStep.ready);
    expect(state().hadError, isFalse);
    await run;
    expect(state().step, SpeedTestStep.ready);
  });

  test('not connected for any reason keeps a direct test running', () {
    final n = notifier();
    n.startTest().ignore();
    final connection = container.read(connectionStateProvider.notifier);
    connection.setError();
    expect(state().step, SpeedTestStep.loading);
    connection.setNoInternet();
    expect(state().step, SpeedTestStep.loading);
    connection.setDisconnected();
    expect(state().step, SpeedTestStep.loading);
    n.stopAndResetTest();
  });

  test('a test that started connected stops when the VPN drops', () {
    final connection = container.read(connectionStateProvider.notifier);
    connection.setConnected();
    final n = notifier();
    n.startTest().ignore();
    expect(state().step, SpeedTestStep.loading);
    connection.setError();
    expect(state().step, SpeedTestStep.ready);
  });

  test('when every request fails the test ends ready, with an error', () async {
    await notifier().startTest();
    final s = state();
    expect(s.step, SpeedTestStep.ready);
    expect(s.hadError, isTrue);
    expect(s.isConnectionStable, isFalse);
    expect(s.currentSpeed, 0.0);
    // The warm-up can't reach the server, so this is a failure, not an
    // unstable result.
    expect(s.errorType, SpeedTestErrorType.testFailed);
    expect(s.testCompleted, isFalse);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
