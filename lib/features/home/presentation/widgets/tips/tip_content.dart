import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One tip: its title (if any) over its message, then [TipLinkCue] when
/// the tip opens a link.
class TipContent extends StatelessWidget {
  const TipContent({
    super.key,
    required this.title,
    required this.message,
    this.showLinkCue = false,
  });

  static const int maxMessageLines = 6;

  final String? title;
  final String message;
  final bool showLinkCue;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title.isNotEmpty)
          Text(
            title,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (title != null && title.isNotEmpty) SizedBox(height: 8.h),
        Text(
          message,
          textAlign: TextAlign.start,
          maxLines: maxMessageLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: Colors.white70,
            fontSize: 15.sp,
            height: 1.3,
          ),
        ),
        if (showLinkCue) ...[SizedBox(height: 8.h), const TipLinkCue()],
      ],
    );
  }
}
