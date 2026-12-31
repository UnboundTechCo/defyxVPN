import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/flag_indicator.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/ping_indicator.dart';

class ConnectedWidget extends StatelessWidget {
  final String text;
  final Color textColor;
  final double fontSize;
  final VoidCallback? onPingRefresh;

  const ConnectedWidget({
    super.key,
    required this.text,
    required this.textColor,
    required this.fontSize,
    this.onPingRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            text,
            key: ValueKey<String>(text),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: fontSize,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w400,
              color: textColor,
              height: 1.1,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 15.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FlagIndicator(),
              SizedBox(width: 10.w),
              AppIcons.wifi(width: 8.w, height: 8.h),
              PingIndicator(onRefresh: onPingRefresh),
            ],
          ),
        ),
      ],
    );
  }
}
