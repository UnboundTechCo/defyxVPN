import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_metrics/metric_status_colors.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each status takes the colours of its background', () {
    expect(
      MetricStatusColors.base(ConnectionStatus.connected),
      AppColors.bottomGradientConnected,
    );
    expect(
      MetricStatusColors.highlight(ConnectionStatus.connected),
      AppColors.middleGradientConnected,
    );
    expect(
      MetricStatusColors.base(ConnectionStatus.error),
      AppColors.bottomGradientFailedToConnect,
    );
    expect(
      MetricStatusColors.highlight(ConnectionStatus.noInternet),
      AppColors.middleGradientNoInternet,
    );
  });

  test('loading and analyzing share the connecting colours', () {
    for (final status in [
      ConnectionStatus.loading,
      ConnectionStatus.analyzing,
    ]) {
      expect(
        MetricStatusColors.base(status),
        AppColors.bottomGradientConnecting,
      );
      expect(
        MetricStatusColors.highlight(status),
        AppColors.middleGradientConnecting,
      );
    }
  });

  test('other statuses fall back to the ready-to-connect colours', () {
    for (final status in [
      ConnectionStatus.disconnected,
      ConnectionStatus.disconnecting,
      ConnectionStatus.coreDown,
    ]) {
      expect(MetricStatusColors.base(status), AppColors.bottomGradient);
      expect(MetricStatusColors.highlight(status), AppColors.middleGradient);
    }
  });
}
