import 'package:flutter/widgets.dart';

/// Fades [child] out as [scroll] leaves the top, gone after [distance].
/// Once gone it takes no taps, focus or screen-reader attention. With
/// [enabled] false it always shows, e.g. on TV, where focus starts on it.
class FadeOnScroll extends StatelessWidget {
  const FadeOnScroll({
    super.key,
    required this.scroll,
    required this.distance,
    required this.child,
    this.enabled = true,
  });

  final ScrollController? scroll;
  final double distance;
  final bool enabled;
  final Widget child;

  /// From 1 (at the top) to 0 (scrolled [distance] or more).
  static double visibilityOf(ScrollController? scroll, double distance) {
    if (scroll == null || !scroll.hasClients || distance <= 0) return 1;
    return (1 - scroll.offset / distance).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final scroll = this.scroll;
    if (!enabled || scroll == null) return child;
    return AnimatedBuilder(
      animation: scroll,
      child: child,
      builder: (context, child) {
        final visibility = visibilityOf(scroll, distance);
        final gone = visibility == 0;
        return Opacity(
          opacity: visibility,
          child: IgnorePointer(
            ignoring: gone,
            child: ExcludeFocus(
              excluding: gone,
              child: ExcludeSemantics(excluding: gone, child: child!),
            ),
          ),
        );
      },
    );
  }
}
