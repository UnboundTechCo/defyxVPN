import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

/// What a story page does when the user acts on it.
class StoryPageActions {
  const StoryPageActions({
    required this.previous,
    required this.next,
    required this.hold,
    required this.close,
    required this.like,
    required this.mute,
    required this.confirmMute,
    required this.cancelMute,
    this.readMore,
  });

  final VoidCallback previous;
  final VoidCallback next;
  final ValueChanged<bool> hold;
  final VoidCallback close;
  final VoidCallback like;
  final VoidCallback mute;
  final VoidCallback confirmMute;
  final VoidCallback cancelMute;

  /// Null when the story has no link.
  final VoidCallback? readMore;
}

/// Taps on the left third go back, elsewhere forward; holding pauses;
/// swiping down closes.
class StoryGestures extends StatelessWidget {
  const StoryGestures({super.key, required this.actions});

  final StoryPageActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      // A screen reader has no thirds to tap: pressing it is the next story
      // and an action the one before.
      builder: (context, constraints) => Semantics(
        button: true,
        label: l10n.spokenNextStory,
        onTap: actions.next,
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.spokenPreviousStory):
              actions.previous,
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (details) =>
              details.localPosition.dx < constraints.maxWidth / 3
              ? actions.previous()
              : actions.next(),
          onLongPressStart: (_) => actions.hold(true),
          onLongPressEnd: (_) => actions.hold(false),
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) > 300) actions.close();
          },
        ),
      ),
    );
  }
}
