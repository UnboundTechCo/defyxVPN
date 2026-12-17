import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/domain/story_text_fit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A text story's text on its color, in the space between the bars and the
/// buttons (Figma Story#3–#5), as big as it fits.
class StoryTextLayer extends StatelessWidget {
  const StoryTextLayer({super.key, required this.story});

  final Story story;

  /// The biggest and smallest sizes, in design points (Story#3 and below #5).
  static const maxSize = 50.0;
  static const minSize = 14.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 8.h;
    return ColoredBox(
      color: story.look.background,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, top + 70.h, 24.w, 151.h),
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
      max: maxSize.sp,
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
