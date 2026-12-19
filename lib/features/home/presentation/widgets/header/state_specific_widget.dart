import 'package:flutter/material.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/no_internet_widget.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/connected_widget.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/default_state_widget.dart';

class StateSpecificWidget extends StatelessWidget {
  final ConnectionStatus status;
  final String text;
  final Color color;
  final double fontSize;
  final VoidCallback? onPingRefresh;

  const StateSpecificWidget({
    super.key,
    required this.status,
    required this.text,
    required this.color,
    required this.fontSize,
    this.onPingRefresh,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ConnectionStatus.noInternet:
        return NoInternetWidget(
          text: text,
          textColor: color,
          fontSize: fontSize,
        );
      case ConnectionStatus.connected:
        return ConnectedWidget(
          text: text,
          textColor: color,
          fontSize: fontSize,
          onPingRefresh: onPingRefresh,
        );
      default:
        return DefaultStateWidget(
          text: text,
          textColor: color,
          fontSize: fontSize,
          status: status,
        );
    }
  }
}
