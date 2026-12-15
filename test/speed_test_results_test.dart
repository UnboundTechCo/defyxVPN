// Results, samples and server timing of the speed test (split from
// speed_test_calculations_test.dart).
import 'package:defyx_vpn/features/speed_test/application/services/results_calculator_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/speed_test_samples.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:defyx_vpn/features/speed_test/data/transfer_sample.dart';

TransferSample _sample(double mbps, {int ms = 500}) {
  final duration = Duration(milliseconds: ms);
  // Inverse of TransferSample.mbps, overhead included.
  final bytes = (mbps * duration.inMicroseconds / 8 / 1.005).round();
  return TransferSample(bytes: bytes, duration: duration);
}

void main() {
  group('ResultsCalculatorService', () {
    test('percentile interpolates between values', () {
      expect(ResultsCalculatorService.percentile([], 0.9), 0);
      expect(ResultsCalculatorService.percentile([7], 0.9), 7);
      expect(ResultsCalculatorService.percentile([1, 2, 3, 4, 5], 0.5), 3);
      expect(
        ResultsCalculatorService.percentile([10, 20], 0.9),
        closeTo(19, 1e-9),
      );
    });

    test('bandwidth leaves out transfers under 10 ms', () {
      final transfers = [
        _sample(900, ms: 2), // too short to mean anything
        _sample(50),
        _sample(52),
        _sample(48),
      ];
      expect(
        ResultsCalculatorService.bandwidth(transfers),
        closeTo(51.6, 0.1),
      );
    });

    test('bandwidth uses short transfers when nothing else exists', () {
      expect(
        ResultsCalculatorService.bandwidth([_sample(30, ms: 5)]),
        closeTo(30, 0.1),
      );
    });

    test('jitter is the average change between consecutive pings', () {
      expect(ResultsCalculatorService.jitter([]), 0);
      expect(ResultsCalculatorService.jitter([100]), 0);
      expect(ResultsCalculatorService.jitter([100, 110, 100, 130]), 17);
    });

    test('calculate fills every field', () {
      final samples = SpeedTestSamples()
        ..downloads.addAll([_sample(40), _sample(50)])
        ..uploads.addAll([_sample(10), _sample(12)])
        ..latenciesMs.addAll([120, 100, 110, 140])
        ..latencyAttempts = 5
        ..latencyFailures = 1;

      final result = ResultsCalculatorService.calculate(samples);
      expect(result.downloadSpeed, closeTo(49, 0.1));
      expect(result.uploadSpeed, closeTo(11.8, 0.1));
      expect(result.ping, 100);
      expect(result.latency, 115);
      expect(result.jitter, 20);
      expect(result.packetLoss, closeTo(20, 1e-9));
    });

    group('isStable', () {
      SpeedTestSamples samples({int attempts = 50, int failures = 0}) =>
          SpeedTestSamples()
            ..requestAttempts = attempts
            ..requestFailures = failures;

      const good = SpeedTestResult(
        downloadSpeed: 25,
        uploadSpeed: 8,
        jitter: 60,
      );

      test('a normal VPN connection is stable', () {
        expect(ResultsCalculatorService.isStable(good, samples()), isTrue);
      });

      test('one or two failed requests are not instability', () {
        expect(
          ResultsCalculatorService.isStable(good, samples(failures: 2)),
          isTrue,
        );
      });

      test('flags many failed requests', () {
        expect(
          ResultsCalculatorService.isStable(good, samples(failures: 10)),
          isFalse,
        );
      });

      test('flags near-zero speed', () {
        expect(
          ResultsCalculatorService.isStable(
            const SpeedTestResult(downloadSpeed: 25, uploadSpeed: 0.05),
            samples(),
          ),
          isFalse,
        );
      });

      test('flags very high jitter', () {
        expect(
          ResultsCalculatorService.isStable(
            const SpeedTestResult(
              downloadSpeed: 25,
              uploadSpeed: 8,
              jitter: 200,
            ),
            samples(),
          ),
          isFalse,
        );
      });
    });
  });

  group('TransferSample', () {
    test('mbps counts 0.5% protocol overhead', () {
      const sample = TransferSample(
        bytes: 1000000,
        duration: Duration(seconds: 1),
      );
      expect(sample.mbps, closeTo(8.04, 1e-9));
    });

    test('zero duration gives 0', () {
      const sample = TransferSample(bytes: 1000, duration: Duration.zero);
      expect(sample.mbps, 0);
    });
  });

  group('SpeedTestClient.parseServerTime', () {
    test('reads cfRequestDuration', () {
      expect(
        SpeedTestClient.parseServerTime('cfRequestDuration;dur=12.5'),
        const Duration(microseconds: 12500),
      );
      expect(
        SpeedTestClient.parseServerTime('cfL4;desc="x", cfReqDur;dur=3'),
        const Duration(milliseconds: 3),
      );
    });

    test('falls back to the sum of cfSpeed entries', () {
      expect(
        SpeedTestClient.parseServerTime(
          'cfSpeedA;dur=1.5, cfSpeedB;dur=2.5',
        ),
        const Duration(milliseconds: 4),
      );
    });

    test('missing or unusable header gives zero', () {
      expect(SpeedTestClient.parseServerTime(null), Duration.zero);
      expect(SpeedTestClient.parseServerTime(''), Duration.zero);
      expect(SpeedTestClient.parseServerTime('foo;dur=9'), Duration.zero);
    });
  });
}
