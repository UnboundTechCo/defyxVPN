import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the gauge while a test runs: stops it and goes back to the start.
class SpeedTestStopButton extends StatelessWidget {
  const SpeedTestStopButton({super.key, required this.onStop});

  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
    return TvFocusable(
      key: const ValueKey('speed-test-stop'),
      onTap: onStop,
      borderRadius: radius,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 10.h),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8.w,
          children: [
            Icon(Icons.stop_rounded, color: Colors.white, size: 18.sp),
            Text(
              AppLocalizations.of(context).speedTestStop,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
