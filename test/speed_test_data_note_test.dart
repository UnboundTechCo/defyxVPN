// What the Speed Test page says about the data a test uses.
import 'package:defyx_vpn/features/speed_test/application/services/results_calculator_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/speed_test_samples.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_data_note.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, SpeedTestState state) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (_, _) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SpeedTestDataNote(state: state)),
      ),
    ),
  );
  await tester.pump();
}

int _usedFor(int bytes) => ResultsCalculatorService.calculate(
  SpeedTestSamples()..transferredBytes = bytes,
).usedMegabytes;

void main() {
  testWidgets('says the most a test uses, before one and while it runs', (
    tester,
  ) async {
    for (final step in SpeedTestStep.values) {
      await _pump(tester, SpeedTestState(step: step));
      expect(find.text('Uses up to about 50 MB'), findsOneWidget);
    }
  });

  testWidgets('says what a finished test used', (tester) async {
    await _pump(
      tester,
      const SpeedTestState(
        testCompleted: true,
        result: SpeedTestResult(usedMegabytes: 31),
      ),
    );
    expect(find.text('This test used about 31 MB'), findsOneWidget);
  });

  test('counts what the line carries around the measured bytes', () {
    expect(_usedFor(26100000), 30);
    expect(_usedFor(0), 1);
  });

  test('both limits fit into what the page says', () {
    final bytes =
        SpeedMeasurementConfig.download.bytes +
        SpeedMeasurementConfig.upload.bytes;
    // The line carried up to 1.27 times the counted bytes when measured.
    expect(
      bytes * 1.27 / 1000000,
      lessThanOrEqualTo(SpeedMeasurementConfig.mostMegabytes),
    );
  });
}
