import 'package:flutter/material.dart';

/// The ring itself: drawn over [child] (outside its bounds by [outset])
/// without affecting layout or hit testing.
class FocusRingOverlay extends StatelessWidget {
  const FocusRingOverlay({
    super.key,
    required this.visible,
    required this.shape,
    required this.borderRadius,
    required this.color,
    required this.width,
    required this.outset,
    required this.fill,
    required this.child,
  });

  final bool visible;
  final BoxShape shape;
  final BorderRadius? borderRadius;
  final Color color;
  final double width;
  final double outset;
  final bool fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ringRadius = shape == BoxShape.circle || borderRadius == null
        ? null
        : borderRadius! + BorderRadius.circular(outset);

    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          left: -outset,
          top: -outset,
          right: -outset,
          bottom: -outset,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: const Duration(milliseconds: 120),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: shape,
                  borderRadius: ringRadius,
                  color: fill ? color.withValues(alpha: 0.12) : null,
                  border: Border.all(color: color, width: width),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
