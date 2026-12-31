import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_bottom_bar.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_hold_hint.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_media.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_mute_toast.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_progress_bars.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_text.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One story full screen (Figma "Story#1–#5"): its video, picture or text,
/// the bars and ✕ at the top, read more, bell and heart at the bottom, and
/// the "don't show again?" toast while [asking], and with [showHoldHint] the
/// one-time "Hold to pause" under the bars ([StoryHoldHint]).
///
/// A video plays while [playing]; a picture or video story reports through
/// [onMediaReady] how long to stay once it is on screen.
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
    this.playing = true,
    this.onMediaReady,
    this.likeFocus,
    this.showHoldHint = false,
  });

  final Story story;
  final int index;
  final int count;
  final Animation<double> progress;
  final bool liked;
  final bool asking;
  final StoryPageActions actions;
  final bool playing;
  final ValueChanged<Duration>? onMediaReady;
  final FocusNode? likeFocus;
  final bool showHoldHint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textDirection = Directionality.of(context);
    final padding = MediaQuery.paddingOf(context);
    final top = padding.top + 8.h;
    final text = story.kind == StoryKind.text;
    return Material(
      color: text ? story.look.background : Colors.black,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(
              child: Directionality(
                textDirection: textDirection,
                child: text
                    ? StoryTextLayer(story: story)
                    : StoryMedia(
                        key: ValueKey('$index:${story.id}'),
                        story: story,
                        playing: playing,
                        onReady: (length) => onMediaReady?.call(length),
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
                  excludeFromSemantics: true,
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
                    label: l10n.close,
                    child: TvFocusable(
                      onTap: actions.close,
                      shape: BoxShape.circle,
                      child: SvgPicture.asset(
                        'assets/icons/story_close.svg',
                        width: 24.w,
                        height: 24.w,
                        excludeFromSemantics: true,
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
            if (showHoldHint && !asking)
              Positioned(
                top: top + 36.h,
                left: 24.w,
                right: 24.w,
                child: Directionality(
                  textDirection: textDirection,
                  child: StoryHoldHint(
                    key: ValueKey('hint:$index:${story.id}'),
                    running: playing,
                  ),
                ),
              ),
            if (asking)
              Positioned(
                top: top - 1.h,
                left: 24.w,
                right: 24.w,
                child: Directionality(
                  textDirection: textDirection,
                  child: StoryMuteToast(story: story, actions: actions),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
