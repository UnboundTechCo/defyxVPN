import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The sync menu's trigger: an icon that spins on update, and the label.
class SyncMenuLabel extends StatelessWidget {
  const SyncMenuLabel({super.key, required this.rotation});

  final Animation<double> rotation;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedBuilder(
          animation: rotation,
          builder: (context, child) {
            return Transform.rotate(
              angle: rotation.value * 2 * 3.14159,
              child: child,
            );
          },
          child: Icon(
            Icons.cached,
            size: 20.sp,
            color: const Color(0xFFD5FFBA),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          AppLocalizations.of(context).synchronization.toUpperCase(),
          style: TextStyle(
            fontSize: 12.sp,
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFD5FFBA),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
