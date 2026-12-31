import 'package:defyx_vpn/core/utils/format_number.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_metrics/metric_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class MetricItemHorizontal extends StatelessWidget {
  final String label;
  final num value;
  final String unit;
  final ConnectionStatus connectionStatus;
  final bool zeroIsValidValue;

  const MetricItemHorizontal({
    super.key,
    required this.label,
    required this.value,
    this.unit = 'Mbps',
    required this.connectionStatus,
    this.zeroIsValidValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final animationService = AnimationService();
    final bool hasValue = zeroIsValidValue ? true : value > 0;

    return MergeSemantics(
      child: SizedBox(
        height: 20.h,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: AppTheme.fontFamily,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            hasValue
                ? RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: numFormatNumber(value),
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontFamily: AppTheme.fontFamily,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                        ),
                        TextSpan(
                          text: " $unit",
                          style: TextStyle(
                            fontSize: 13.sp,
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
                      width: 57.w,
                      height: 11.h,
                      decoration: BoxDecoration(
                        color: MetricStatusColors.base(connectionStatus),
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
