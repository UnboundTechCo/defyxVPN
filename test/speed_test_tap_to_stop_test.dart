import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_content.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_start_button.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Holds a fixed step and counts the starts and stops.
class _FakeSpeedTest extends SpeedTestNotifier {
  _FakeSpeedTest(this.initial);

  final SpeedTestState initial;
  int stops = 0;
  int starts = 0;

  @override
  SpeedTestState build() => initial;

  @override
  void stopAndResetTest() => stops++;

  @override
  Future<void> startTest() async => starts++;
}

Future<_FakeSpeedTest> _pump(WidgetTester tester, SpeedTestStep step) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final state = SpeedTestState(step: step);
  final fake = _FakeSpeedTest(state);
  // A fresh scope each time: overrides don't change in a mounted one.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [speedTestProvider.overrideWith(() => fake)],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SpeedTestContent(
              state: state,
              connectionStatus: ConnectionStatus.disconnected,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return fake;
}

void main() {
  setUp(() {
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
  });

  testWidgets('tapping where the test was started stops it, in every step', (
    tester,
  ) async {
    await _pump(tester, SpeedTestStep.ready);
    final startSpot = tester.getCenter(find.byType(SpeedTestStartButton));
    for (final step in [
      SpeedTestStep.loading,
      SpeedTestStep.download,
      SpeedTestStep.upload,
    ]) {
      final fake = await _pump(tester, step);
      await tester.tapAt(startSpot);
      await tester.pump();
      expect(fake.stops, 1, reason: step.name);
    }
  });

  testWidgets('a tap on an empty part of the gauge stops it too', (
    tester,
  ) async {
    final fake = await _pump(tester, SpeedTestStep.download);
    await tester.tapAt(const Offset(40, 60));
    await tester.pump();
    expect(fake.stops, 1);
  });

  testWidgets('before a test runs, the same spot starts one', (tester) async {
    final fake = await _pump(tester, SpeedTestStep.ready);
    await tester.tap(find.byType(SpeedTestStartButton));
    await tester.pump();
    expect(fake.starts, 1);
    expect(fake.stops, 0);
  });
}
