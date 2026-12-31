import 'package:defyx_vpn/core/utils/format_number.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_metrics/metric_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class MetricItemCompact extends StatelessWidget {
  final String label;
  final num value;
  final String unit;
  final ConnectionStatus connectionStatus;
  final String Function(num value) format;

  const MetricItemCompact({
    super.key,
    required this.label,
    required this.value,
    this.unit = 'Mbps',
    required this.connectionStatus,
    this.format = numFormatNumber,
  });

  @override
  Widget build(BuildContext context) {
    final animationService = AnimationService();
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 6.h,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
          ),
          value > 0
              ? RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: format(value),
                        style: TextStyle(
                          fontSize: 26.sp,
                          fontFamily: AppTheme.fontFamily,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 1.0,
                        ),
                      ),
                      TextSpan(
                        text: " $unit",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontFamily: AppTheme.fontFamily,
                          color: Colors.grey.shade500,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                )
              : Shimmer.fromColors(
                  baseColor: MetricStatusColors.base(connectionStatus),
                  highlightColor: MetricStatusColors.highlight(
                    connectionStatus,
                  ),
                  enabled: animationService.shouldAnimate(),
                  child: Container(
                    width: 75.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: MetricStatusColors.base(connectionStatus),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
