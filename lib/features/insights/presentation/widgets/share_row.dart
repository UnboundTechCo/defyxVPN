import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/locale_text_direction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One row of a top list: a bar for its share, then its name, laid out
/// left to right in every locale; only the name follows the language.
class ShareRow extends StatelessWidget {
  const ShareRow({
    super.key,
    required this.name,
    required this.fraction,
    required this.time,
    required this.color,
  });

  final String name;
  final double fraction;
  final String time;

  /// The bar's color.
  final Color color;

  /// The distance from one row to the next.
  static const double pitch = 19;

  @override
  Widget build(BuildContext context) {
    final height = 11.w;
    return Semantics(
      label: '$name: $time',
      excludeSemantics: true,
      child: SizedBox(
        height: pitch.h,
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Align(
                  alignment: Alignment.centerLeft,
                  // Even the least share shows as a sliver.
                  child: Container(
                    width: math.max(
                      4.w,
                      constraints.maxWidth * fraction.clamp(0.0, 1.0),
                    ),
                    height: height,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            SizedBox(
              width: 56.w,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                textDirection: localeTextDirection(context),
                style: InsightsStyle.item(size: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
