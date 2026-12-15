import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The quick menu's last line: the copyright and the app version.
class QuickMenuFooter extends StatelessWidget {
  const QuickMenuFooter({super.key, required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '© DEFYX',
            style: TextStyle(
              fontSize: 17.sp,
              color: const Color(0xff747474),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            version,
            style: TextStyle(
              fontSize: 14.sp,
              color: const Color(0xff141414),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
