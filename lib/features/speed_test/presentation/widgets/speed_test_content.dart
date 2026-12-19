import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_download_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_loading_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_ready_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_state/speed_test_upload_state.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_stop_button.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_toast_message.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The speed test page under its header: the view for the current step,
/// with the error toast over the ready view after a failed test.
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
    final content = _buildContent(context, ref, state, connectionStatus);
    if (!speedTestRunning(state.step)) return content;
    // Right under the gauge: the page's bottom lies behind the nav bar.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: content),
        SpeedTestStopButton(onStop: () => _stop(ref)),
      ],
    );
  }

  void _stop(WidgetRef ref) =>
      ref.read(speedTestProvider.notifier).stopAndResetTest();

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    SpeedTestState state,
    conn.ConnectionStatus connectionStatus,
  ) {
    final mainContent = _buildMainContent(ref, state, connectionStatus);
    final shouldShowToast = _shouldShowToastOverlay(state);

    if (!shouldShowToast) {
      return mainContent;
    }

    return _buildContentWithToast(
      mainContent,
      _errorMessage(context, state.errorType!),
    );
  }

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

  bool _shouldShowToastOverlay(SpeedTestState state) {
    return state.errorType != null && (state.step == SpeedTestStep.ready);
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

  Widget _buildContentWithToast(Widget mainContent, String errorMessage) {
    return Stack(
      children: [
        mainContent,
        Positioned(
          left: 0,
          right: 0,
          bottom: 100.h,
          child: SpeedTestToastMessage(message: errorMessage),
        ),
        // TODO: After fixing ads issue, enable this code to show ads overlay
        /*
        Positioned(
          left: 0,
          right: 0,
          bottom: 100.h,
          child: SpeedTestAdsOverlay(
              adsWidget: _adsWidget,
        ),
        */
      ],
    );
  }
}
