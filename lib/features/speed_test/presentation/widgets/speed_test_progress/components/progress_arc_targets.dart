import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';

/// How full the upload and download arcs are at [step] with [progress]:
/// only the running direction's arc fills; outside the two transfer steps
/// both show [progress].
({double upload, double download}) progressArcTargets(
  SpeedTestStep? step,
  double progress,
) => switch (step) {
  SpeedTestStep.upload => (upload: progress, download: 0.0),
  SpeedTestStep.download => (upload: 0.0, download: progress),
  _ => (upload: progress, download: progress),
};
