import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A short sheet saying what one part of the Insights screen means: its
/// [title], the explanation and, for a check, where it stands [now].
class InsightsExplainer extends StatelessWidget {
  const InsightsExplainer({
    super.key,
    required this.title,
    required this.body,
    this.now,
  });

  final String title;
  final String body;
  final String? now;

  static const Color _background = Color(0xFF1E2725);

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String body,
    String? now,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (_) => InsightsExplainer(title: title, body: body, now: now),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      // Clear of the system's gesture bar or buttons.
      margin: EdgeInsets.fromLTRB(
        12.w,
        0,
        12.w,
        12.h + MediaQuery.viewPaddingOf(context).bottom,
      ),
      padding: EdgeInsets.fromLTRB(22.w, 22.h, 22.w, 16.h),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            body,
            style: InsightsStyle.item(
              color: const Color(0xFFC0C0C0),
              size: 15,
            ).copyWith(height: 1.4),
          ),
          if (now != null) ...[
            SizedBox(height: 12.h),
            Text(now!, style: InsightsStyle.item(color: InsightsStyle.bar)),
          ],
          SizedBox(height: 14.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TvFocusable(
              autofocus: true,
              borderRadius: BorderRadius.circular(100.r),
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Text(
                  l10n.gotIt,
                  style: InsightsStyle.item(
                    color: InsightsStyle.barSelected,
                    size: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
