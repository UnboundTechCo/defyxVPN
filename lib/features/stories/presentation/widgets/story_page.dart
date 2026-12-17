import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_bottom_bar.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_progress_bars.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One story full screen (Figma "Story#3–#5"): its text on its color, the
/// bars and ✕ at the top, read more, bell and heart at the bottom, and the
/// "don't show again?" toast while [asking].
///
/// The bars and buttons keep their places in right-to-left languages; only
/// the story's text and the toast follow the language.
class StoryPage extends StatelessWidget {
  const StoryPage({
    super.key,
    required this.story,
    required this.index,
    required this.count,
    required this.progress,
    required this.liked,
    required this.asking,
    required this.actions,
    this.likeFocus,
  });

  final Story story;
  final int index;
  final int count;
  final Animation<double> progress;
  final bool liked;
  final bool asking;
  final StoryPageActions actions;
  final FocusNode? likeFocus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textDirection = Directionality.of(context);
    final padding = MediaQuery.paddingOf(context);
    final top = padding.top + 8.h;
    return Material(
      color: story.look.background,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24.w, top + 70.h, 24.w, 151.h),
                child: Directionality(
                  textDirection: textDirection,
                  child: _StoryText(story: story),
                ),
              ),
            ),
            Positioned.fill(child: StoryGestures(actions: actions)),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/story_top_shade.png',
                  height: top + 86.h,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Positioned(
              top: top,
              left: 22.w,
              right: 16.w,
              child: Row(
                children: [
                  Expanded(
                    child: StoryProgressBars(
                      count: count,
                      index: index,
                      progress: progress,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Semantics(
                    button: true,
                    label: l10n.close,
                    child: TvFocusable(
                      onTap: actions.close,
                      shape: BoxShape.circle,
                      child: SvgPicture.asset(
                        'assets/icons/story_close.svg',
                        width: 24.w,
                        height: 24.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24.w,
              right: 24.w,
              bottom: padding.bottom + 55.h,
              child: StoryBottomBar(
                actions: actions,
                liked: liked,
                likeFocus: likeFocus,
              ),
            ),
            if (asking)
              Positioned(
                top: top - 1.h,
                left: 24.w,
                right: 24.w,
                child: Directionality(
                  textDirection: textDirection,
                  child: DefyxToast(
                    message: l10n.storyMuteQuestion,
                    actions: [
                      DefyxToastAction(
                        label: l10n.storyMuteYes,
                        onTap: actions.confirmMute,
                      ),
                      DefyxToastAction(
                        label: l10n.storyMuteCancel,
                        color: DefyxToast.secondaryActionColor,
                        onTap: actions.cancelMute,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The story's text, its size by its length, made smaller if it would not
/// fit.
class _StoryText extends StatelessWidget {
  const _StoryText({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final type = storyTextStyleFor(story.text);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(
          width: 343.w,
          child: Text(
            story.text,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w700,
              color: story.look.text,
              fontSize: type.size.sp,
              height: type.height,
            ),
          ),
        ),
      ),
    );
  }
}
