import 'package:flutter/widgets.dart';

/// A box filled with [gradient], as a [BoxDecoration] with that gradient
/// fills it, but drawn in a single pass.
///
/// Impeller, Flutter's renderer on Windows and Linux, draws an anti-aliased
/// shape filled with a gradient through a chain of offscreen passes: the
/// shape's mask, the gradient, a blend of the two and a copy back
/// (flutter/flutter#190401). A [BoxDecoration] always draws anti-aliased, so
/// a gradient the size of the window cost several window-sized passes on
/// every frame in which anything on the screen moved. A box hardly needs
/// anti-aliasing: its edges are straight, and one that falls between two
/// pixels only snaps to one of them. Without it Impeller draws the gradient
/// straight into the frame, a vertical or horizontal one as a few triangles
/// coloured at their corners.
class GradientBox extends StatelessWidget {
  const GradientBox({super.key, required this.gradient, this.child});

  final Gradient gradient;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientPainter(gradient, Directionality.maybeOf(context)),
      child: child,
    );
  }
}

class _GradientPainter extends CustomPainter {
  const _GradientPainter(this.gradient, this.textDirection);

  final Gradient gradient;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = gradient.createShader(rect, textDirection: textDirection)
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_GradientPainter oldDelegate) =>
      oldDelegate.gradient != gradient ||
      oldDelegate.textDirection != textDirection;
}
