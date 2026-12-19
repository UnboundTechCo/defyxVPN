import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';

class NoInternetWidget extends StatelessWidget {
  final String text;
  final Color textColor;
  final double fontSize;

  const NoInternetWidget({
    super.key,
    required this.text,
    required this.textColor,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            text,
            key: ValueKey<String>(text),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: fontSize,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w500,
              color: textColor,
              height: 1.1,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        AppIcons.noWifi(width: 20.w, height: 20.h),
      ],
    );
  }
}
