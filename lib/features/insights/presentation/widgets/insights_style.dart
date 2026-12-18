import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Insights screen's colors and small text styles.
abstract final class InsightsStyle {
  static const Color secure = Color(0xFF21AD86);
  static const Color notSecure = Color(0xFFD9B639);
  static const Color bar = Color(0xFF14B8B0);
  static const Color barSelected = Color(0xFF4DF7F0);
  static const Color barTrack = Color(0x1A14B8B0);
  static const Color card = Color(0x33000000);
  static const Color headline = Color(0xFFFFC927);

  /// The small upper-case labels over each part.
  static TextStyle label() => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 11.sp,
    letterSpacing: 0.4,
    fontWeight: FontWeight.w500,
    color: Colors.white54,
  );

  static TextStyle item({Color color = Colors.white}) => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: color,
  );
}

/// A part's upper-case label.
class InsightsLabel extends StatelessWidget {
  const InsightsLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: InsightsStyle.label(),
  );
}
