import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_progress/components/progress_arc_targets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the running direction fills', () {
    expect(progressArcTargets(SpeedTestStep.upload, 0.4), (
      upload: 0.4,
      download: 0.0,
    ));
    expect(progressArcTargets(SpeedTestStep.download, 0.7), (
      upload: 0.0,
      download: 0.7,
    ));
  });

  test('other steps fill both arcs alike', () {
    expect(progressArcTargets(null, 0.2), (upload: 0.2, download: 0.2));
    expect(progressArcTargets(SpeedTestStep.ready, 0), (
      upload: 0.0,
      download: 0.0,
    ));
  });
}
