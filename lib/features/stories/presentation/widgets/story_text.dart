import 'dart:math' as math;

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/domain/story_text_fit.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A text story's text on its color, inside its safe area between the bars
/// and the buttons (Figma Story#3–#5): at the size its length asks for
/// (storyTextSizeFor), smaller when that doesn't fit.
class StoryTextLayer extends StatelessWidget {
  const StoryTextLayer({super.key, required this.story});

  final Story story;

  /// The smallest size, in design points (below Story#5).
  static const minSize = 14.0;

  /// Where the text may go: between the design's rulers, 157 from the top and
  /// 184 from the bottom of the screen, and 24 from the sides. Where the
  /// system's bars or wide buttons need more, it also stays below the bars
  /// and ✕, and 30 above the buttons (they sit 55 above the bottom inset and
  /// are 66 tall).
  static EdgeInsets safeArea(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final buttonsTop = padding.bottom + 55.h + StoryCircleButton.size.w;
    return EdgeInsets.fromLTRB(
      24.w,
      math.max(157.h, padding.top + 78.h),
      24.w,
      math.max(184.h, buttonsTop + 30.h),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: story.look.background,
      child: Padding(
        padding: safeArea(context),
        child: LayoutBuilder(
          builder: (context, box) => _fitted(context, box.biggest),
        ),
      ),
    );
  }

  Widget _fitted(BuildContext context, Size box) {
    final style = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontWeight: FontWeight.w700,
      color: story.look.text,
    );
    final fit = fitStoryText(
      story.text,
      style: style,
      box: box,
      direction: Directionality.of(context),
      min: minSize.sp,
      max: storyTextSizeFor(story.text).sp,
    );
    // Shrinks as a whole only when even the smallest size is too big.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(
          width: box.width,
          child: Text(
            story.text,
            textScaler: TextScaler.noScaling,
            style: style.copyWith(fontSize: fit.size, height: fit.height),
          ),
        ),
      ),
    );
  }
}
