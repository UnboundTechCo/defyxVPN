import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/locale_text_direction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The light pill by the selected bar: an [icon] and the day's amount.
class ChartTooltip extends StatelessWidget {
  const ChartTooltip({
    super.key,
    this.icon = Icons.timer_outlined,
    this.iconColor = InsightsStyle.tooltipText,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  static double get iconSize => 11.sp;
  static double get gap => 2.w;
  static double get padding => 5.w;
  static double get height => 16.h;

  static TextStyle style() => InsightsStyle.item(
    color: InsightsStyle.tooltipText,
    size: 12,
  ).copyWith(fontWeight: FontWeight.w500, height: 1);

  /// The pill's width for [text], so the chart can keep it on screen.
  static double widthOf(BuildContext context, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style()),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = 2 * padding + iconSize + gap + painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: EdgeInsets.symmetric(horizontal: padding),
    decoration: BoxDecoration(
      color: InsightsStyle.tooltip,
      borderRadius: BorderRadius.circular(height / 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: iconColor),
        SizedBox(width: gap),
        Text(
          text,
          maxLines: 1,
          textDirection: localeTextDirection(context),
          style: style(),
        ),
      ],
    ),
  );
}
