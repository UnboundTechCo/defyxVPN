import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_download_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_loading_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_ready_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_upload_state.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';

/// The speed test page under its header: the view for the current step.
/// A failed or unstable test is told in the app's toast.
class SpeedTestContent extends ConsumerWidget {
  const SpeedTestContent({
    super.key,
    required this.state,
    required this.connectionStatus,
  });

  final SpeedTestState state;
  final conn.ConnectionStatus connectionStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(speedTestProvider.select(_shownError), (previous, next) {
      if (next != null && next != previous) {
        ToastUtil.showToast(_errorMessage(context, next));
      }
    });
    return _buildMainContent(ref, state, connectionStatus);
  }

  /// The error to tell once a test ends with one.
  static SpeedTestErrorType? _shownError(SpeedTestState state) =>
      state.step == SpeedTestStep.ready ? state.errorType : null;

  /// A tap on the gauge, where the test was started, stops a running test.
  void _stop(WidgetRef ref) =>
      ref.read(speedTestProvider.notifier).stopAndResetTest();

  Widget _buildMainContent(
    WidgetRef ref,
    SpeedTestState state,
    conn.ConnectionStatus connectionStatus,
  ) {
    if (state.step == SpeedTestStep.ready &&
        !connectionValidForSpeedTest(connectionStatus)) {
      AppLog.debug(
        'Connection not valid, showing loading state. Status: $connectionStatus',
      );
      return const SpeedTestLoadingState();
    }

    switch (state.step) {
      case SpeedTestStep.ready:
        return SpeedTestReadyState(
          onRetry: () {
            ref.read(speedTestProvider.notifier).startTest();
          },
        );
      case SpeedTestStep.loading:
        return SpeedTestLoadingState(onStop: () => _stop(ref));
      case SpeedTestStep.download:
        return SpeedTestDownloadState(state: state, onStop: () => _stop(ref));
      case SpeedTestStep.upload:
        return SpeedTestUploadState(state: state, onStop: () => _stop(ref));
    }
  }

  String _errorMessage(BuildContext context, SpeedTestErrorType errorType) {
    final l10n = AppLocalizations.of(context);
    switch (errorType) {
      case SpeedTestErrorType.testFailed:
        return l10n.speedTestFailed;
      case SpeedTestErrorType.connectionUnstable:
        return l10n.speedTestConnectionUnstable;
    }
  }
}
