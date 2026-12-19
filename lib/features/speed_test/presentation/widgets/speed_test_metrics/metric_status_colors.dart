import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/painting.dart';

/// The speed-test metrics' colours for each connection status, which follow
/// the background gradient. Shared by MetricItemCompact and
/// MetricItemHorizontal.
abstract final class MetricStatusColors {
  /// The metric's colour, and the shimmer's base while it loads.
  static Color base(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.connected:
        return AppColors.bottomGradientConnected;
      case ConnectionStatus.disconnected:
        return AppColors.bottomGradient;
      case ConnectionStatus.noInternet:
        return AppColors.bottomGradientNoInternet;
      case ConnectionStatus.error:
        return AppColors.bottomGradientFailedToConnect;
      case ConnectionStatus.loading:
      case ConnectionStatus.analyzing:
        return AppColors.bottomGradientConnecting;
      default:
        return AppColors.bottomGradient;
    }
  }

  /// The shimmer's highlight while the metric loads.
  static Color highlight(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.connected:
        return AppColors.middleGradientConnected;
      case ConnectionStatus.disconnected:
        return AppColors.middleGradient;
      case ConnectionStatus.noInternet:
        return AppColors.middleGradientNoInternet;
      case ConnectionStatus.error:
        return AppColors.middleGradientFailedToConnect;
      case ConnectionStatus.loading:
      case ConnectionStatus.analyzing:
        return AppColors.middleGradientConnecting;
      default:
        return AppColors.middleGradient;
    }
  }
}
