import 'package:defyx_vpn/features/stories/presentation/widgets/story_buttons.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The bottom of a story: "Read more" at the start when it has a link; the
/// bell and, lying over its edge, the heart at the end (Figma Story#4).
class StoryBottomBar extends StatelessWidget {
  const StoryBottomBar({
    super.key,
    required this.actions,
    required this.liked,
    this.likeFocus,
  });

  final StoryPageActions actions;
  final bool liked;
  final FocusNode? likeFocus;

  /// How far the heart lies over the bell.
  static const double _overlap = 11;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = StoryCircleButton.size.w;
    final readMore = actions.readMore;
    return Row(
      children: [
        if (readMore != null)
          StoryReadMoreButton(label: l10n.storyReadMore, onTap: readMore),
        const Spacer(),
        SizedBox(
          width: 2 * size - _overlap.w,
          height: size,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                child: StoryCircleButton(
                  color: StoryCircleButton.muteColor,
                  icon: 'story_mute',
                  label: l10n.storyMute,
                  onTap: actions.mute,
                ),
              ),
              Positioned(
                right: 0,
                child: StoryCircleButton(
                  color: StoryCircleButton.likeColor,
                  icon: liked ? 'story_like_filled' : 'story_like',
                  label: l10n.storyLike,
                  selected: liked,
                  focusNode: likeFocus,
                  onTap: actions.like,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
