import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_page_actions.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/swipe_to_dismiss.dart';
import 'package:flutter/material.dart';

/// Asks before the bell stops [story]'s whole topic, by its name (Figma
/// Story#2), or only [story] when it has no topic. Swiping it away is
/// the same as Cancel.
class StoryMuteToast extends StatelessWidget {
  const StoryMuteToast({super.key, required this.story, required this.actions});

  final Story story;
  final StoryPageActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topic = story.topic;
    final language = Localizations.localeOf(context).languageCode;
    final toast = DefyxToast(
      message: topic == null
          ? l10n.storyMuteQuestion
          : l10n.storyMuteTopicQuestion(topic.nameIn(language)),
      actions: [
        DefyxToastAction(label: l10n.storyMuteYes, onTap: actions.confirmMute),
        DefyxToastAction(
          label: l10n.storyMuteCancel,
          color: DefyxToast.secondaryActionColor,
          onTap: actions.cancelMute,
        ),
      ],
    );
    return SwipeToDismiss(onDismissed: actions.cancelMute, child: toast);
  }
}
