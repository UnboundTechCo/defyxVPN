import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_progress/speed_test_progress_indicator.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The gauge while the test measures latency, or waits for the VPN to
/// settle. With [onStop], tapping the gauge stops the running test.
class SpeedTestLoadingState extends ConsumerWidget {
  const SpeedTestLoadingState({super.key, this.onStop});

  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(speedTestProvider);
    final connectionState = ref.watch(connectionStateProvider);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SpeedTestProgressIndicator(
            progress: 0.0,
            color: Colors.transparent,
            showButton: false,
            showLoadingIndicator: true,
            result: state.result,
            connectionStatus: connectionState.status,
            currentStep: SpeedTestStep.loading,
            onStop: onStop,
          ),
        ),
      ],
    );
  }
}
