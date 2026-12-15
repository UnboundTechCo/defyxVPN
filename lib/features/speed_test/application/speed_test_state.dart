import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';

enum SpeedTestErrorType { testFailed, connectionUnstable }

class SpeedTestState {
  final SpeedTestStep step;
  final SpeedTestResult result;
  final bool isConnectionStable;
  final SpeedTestErrorType? errorType;

  /// Smoothed live speed of the running direction, in Mbps.
  final double currentSpeed;
  final bool hadError;
  final bool testCompleted;

  const SpeedTestState({
    this.step = SpeedTestStep.ready,
    this.result = const SpeedTestResult(),
    this.isConnectionStable = true,
    this.errorType,
    this.currentSpeed = 0.0,
    this.hadError = false,
    this.testCompleted = false,
  });

  SpeedTestState copyWith({
    SpeedTestStep? step,
    SpeedTestResult? result,
    bool? isConnectionStable,
    SpeedTestErrorType? errorType,
    bool clearErrorMessage = false,
    double? currentSpeed,
    bool? hadError,
    bool? testCompleted,
  }) {
    return SpeedTestState(
      step: step ?? this.step,
      result: result ?? this.result,
      isConnectionStable: isConnectionStable ?? this.isConnectionStable,
      errorType: clearErrorMessage ? null : (errorType ?? this.errorType),
      currentSpeed: currentSpeed ?? this.currentSpeed,
      hadError: hadError ?? this.hadError,
      testCompleted: testCompleted ?? this.testCompleted,
    );
  }
}
