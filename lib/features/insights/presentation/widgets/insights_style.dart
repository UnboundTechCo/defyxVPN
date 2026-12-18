import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Insights screen's colors, text styles and duration format.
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

  static String duration(AppLocalizations l10n, Duration d) => d.inHours == 0
      ? l10n.insightsMinutes(d.inMinutes)
      : l10n.insightsDuration(d.inHours, d.inMinutes % 60);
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

/// A labelled dark card.
class InsightsCard extends StatelessWidget {
  const InsightsCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InsightsLabel(title),
      SizedBox(height: 8.h),
      Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: InsightsStyle.card,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: child,
      ),
    ],
  );
}

/// A small text button inside a card.
class InsightsLink extends StatelessWidget {
  const InsightsLink({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: InsightsStyle.barSelected,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      minimumSize: Size(0, 32.h),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      text,
      style: InsightsStyle.item(color: InsightsStyle.barSelected),
    ),
  );
}
