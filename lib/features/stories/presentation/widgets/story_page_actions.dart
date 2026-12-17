import 'package:flutter/material.dart';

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
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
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
    );
  }
}
