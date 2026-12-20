import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Whether to show [StoryHoldHint]: on the [first] story of each opening,
/// on a touch screen, until the user has held a story once.
bool showStoryHoldHint(StoryMarks? marks, {required bool first}) =>
    first && !TvSupport.isTv && marks != null && !marks.pauseLearned;

/// "Hold to pause", under the bars until the user has held a story once.
/// Touches go through it to the story, so holding on it pauses too.
class StoryHoldHint extends StatelessWidget {
  const StoryHoldHint({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.pause_rounded, size: 16.sp, color: Colors.white),
                SizedBox(width: 6.w),
                Text(
                  AppLocalizations.of(context).storyHoldToPause,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
