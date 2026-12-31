import 'dart:math';

import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:defyx_vpn/features/speed_test/application/services/speed_test_samples.dart';

class ResultsCalculatorService {
  static SpeedTestResult calculate(SpeedTestSamples samples) {
    final latencies = samples.latenciesMs;

    return SpeedTestResult(
      downloadSpeed: samples.downloadMbps,
      uploadSpeed: samples.uploadMbps,
      ping: latencies.isEmpty ? 0 : latencies.reduce((a, b) => a < b ? a : b),
      latency: medianLatency(samples),
      jitter: jitter(latencies),
      packetLoss: samples.latencyAttempts == 0
          ? 0.0
          : samples.latencyFailures / samples.latencyAttempts * 100,
      usedMegabytes: usedMegabytes(samples.transferredBytes),
    );
  }

  /// About what the line carried for a test that moved [bytes], at least 1.
  static int usedMegabytes(int bytes) =>
      max(1, (bytes * SpeedMeasurementConfig.lineOverhead / 1000000).round());

  /// The usual round trip in milliseconds, 0 when none was measured.
  static int medianLatency(SpeedTestSamples samples) => percentile(
    samples.latenciesMs.map((e) => e.toDouble()).toList(),
    SpeedMeasurementConfig.latencyPercentile,
  ).round();

  /// Average change between consecutive pings.
  static int jitter(List<int> latenciesMs) {
    if (latenciesMs.length < 2) return 0;
    var sum = 0;
    for (var i = 1; i < latenciesMs.length; i++) {
      sum += (latenciesMs[i] - latenciesMs[i - 1]).abs();
    }
    return (sum / (latenciesMs.length - 1)).round();
  }

  /// Linear-interpolated percentile, [p] in 0..1.
  static double percentile(List<double> values, double p) {
    if (values.isEmpty) return 0.0;
    final sorted = List<double>.from(values)..sort();
    final position = p.clamp(0.0, 1.0) * (sorted.length - 1);
    final lower = position.floor();
    final upper = position.ceil();
    if (lower == upper) return sorted[lower];
    return sorted[lower] + (sorted[upper] - sorted[lower]) * (position - lower);
  }

  /// False when the connection is too slow, loses too many requests or its
  /// latency swings too much for the result to be meaningful.
  static bool isStable(SpeedTestResult result, SpeedTestSamples samples) {
    final failureRate = samples.requestAttempts == 0
        ? 0.0
        : samples.requestFailures / samples.requestAttempts;

    return result.downloadSpeed >=
            SpeedMeasurementConfig.unstableMinSpeedMbps &&
        result.uploadSpeed >= SpeedMeasurementConfig.unstableMinSpeedMbps &&
        failureRate < SpeedMeasurementConfig.unstableFailureRate &&
        result.jitter <= SpeedMeasurementConfig.unstableJitterMs;
  }
}
