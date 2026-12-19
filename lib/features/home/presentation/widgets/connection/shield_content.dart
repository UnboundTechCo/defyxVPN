import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as vpn;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Inside the shield: the status icon, with the scan animation over it
/// while connecting.
class ShieldContent extends StatelessWidget {
  const ShieldContent({
    super.key,
    required this.status,
    required this.iconSize,
    required this.animationSize,
  });

  final vpn.ConnectionStatus status;
  final double iconSize;
  final double animationSize;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Base icon - now properly masked within shield
        _buildStatusIcon(status),

        // Loading animation overlay - now properly masked within shield
        if (status == vpn.ConnectionStatus.loading ||
            status == vpn.ConnectionStatus.analyzing)
          _buildLoadingAnimation(),
      ],
    );
  }

  Widget _buildStatusIcon(vpn.ConnectionStatus status) {
    Widget icon;
    switch (status) {
      case vpn.ConnectionStatus.connected:
        icon = AppIcons.defyxCheck(width: iconSize, height: iconSize);
        break;
      case vpn.ConnectionStatus.noInternet:
        icon = AppIcons.defyxError(width: iconSize, height: iconSize);
        break;
      case vpn.ConnectionStatus.error:
        icon = AppIcons.defyxReload(width: iconSize, height: iconSize);
        break;
      case vpn.ConnectionStatus.loading:
      case vpn.ConnectionStatus.analyzing:
        icon = AppIcons.defyxLoading(width: iconSize, height: iconSize);
        break;
      case vpn.ConnectionStatus.disconnected:
      default:
        icon = AppIcons.defyxStandby(width: iconSize, height: iconSize);
    }

    return icon;
  }

  Widget _buildLoadingAnimation() {
    return Lottie.asset(
      'assets/lottie/scan.json',
      width: animationSize,
      height: animationSize,
      fit: BoxFit.cover,
      // Ensure animation stays within the shield bounds
      alignment: Alignment.center,
    );
  }
}
