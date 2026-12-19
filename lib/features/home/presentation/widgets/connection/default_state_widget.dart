import 'package:flutter/material.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

class DefaultStateWidget extends StatelessWidget {
  final String text;
  final Color textColor;
  final double fontSize;
  final ConnectionStatus status;

  const DefaultStateWidget({
    super.key,
    required this.text,
    required this.textColor,
    required this.fontSize,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      key: ValueKey<String>(text),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.start,
      style: TextStyle(
        fontSize: fontSize,
        fontFamily: AppTheme.fontFamily,
        fontWeight: status == ConnectionStatus.error
            ? FontWeight.w300
            : FontWeight.w400,
        color: textColor,
        height: 1.1,
      ),
    );
  }
}
