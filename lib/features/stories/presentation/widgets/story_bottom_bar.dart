import 'package:defyx_vpn/features/stories/presentation/widgets/story_buttons.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The bottom of a story: the bell on the left, "Read more" in the middle when
/// it has a link, and the heart on the right (Figma Story#4), in every
/// language: the page lays its bars and buttons out left to right.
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readMore = actions.readMore;
    return Row(
      textDirection: TextDirection.ltr,
      // The bell and the heart are as wide, so this centres "Read more".
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        StoryCircleButton(
          color: StoryCircleButton.muteColor,
          icon: 'story_mute',
          label: l10n.storyMute,
          onTap: actions.mute,
        ),
        if (readMore != null)
          StoryReadMoreButton(label: l10n.storyReadMore, onTap: readMore),
        StoryCircleButton(
          color: StoryCircleButton.likeColor,
          icon: liked ? 'story_like_filled' : 'story_like',
          label: l10n.storyLike,
          selected: liked,
          focusNode: likeFocus,
          onTap: actions.like,
        ),
      ],
    );
  }
}
