import 'package:flutter/widgets.dart';

/// Runs [run] once the route around [context] has finished coming in, or at
/// once when it already has. Returns what stops the wait, for a page that
/// goes away first.
VoidCallback whenRouteShown(BuildContext context, VoidCallback run) {
  final animation = ModalRoute.of(context)?.animation;
  if (animation == null || animation.isCompleted) {
    run();
    return () {};
  }
  late final AnimationStatusListener listener;
  listener = (status) {
    if (status != AnimationStatus.completed) return;
    animation.removeStatusListener(listener);
    run();
  };
  animation.addStatusListener(listener);
  return () => animation.removeStatusListener(listener);
}
