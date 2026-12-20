import 'package:flutter/animation.dart';

/// Why a story's bar stands still: the user holds the story ([held]),
/// answers the mute toast ([asking]) or reads its link ([away]), or its
/// picture or video is still loading ([waiting]). Runs [bar] when nothing
/// holds it.
class StoryPause {
  StoryPause(this.bar);

  final AnimationController bar;
  bool held = false;
  bool asking = false;
  bool away = false;
  bool waiting = false;

  bool get running => !held && !asking && !away && !waiting;

  /// Applies [change], then stops or runs the bar to match.
  void change(void Function(StoryPause pause) change) {
    change(this);
    if (!running) {
      bar.stop();
    } else if (!bar.isCompleted) {
      bar.forward();
    }
  }
}
