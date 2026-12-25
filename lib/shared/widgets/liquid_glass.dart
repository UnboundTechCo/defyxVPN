import 'dart:ui';

import 'package:flutter/material.dart';

/// A round button's "liquid glass", in the manner of iOS: what is behind
/// it shows through clearer and a little more vivid than through frosted
/// glass ([GlassBox]), with a bright rim lit from the top left, a soft glow
/// inside the lower edge and a light shadow under it.
class LiquidGlassCircle extends StatelessWidget {
  const LiquidGlassCircle({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  /// Brightens colours behind the glass a little, as liquid glass does.
  static const List<double> _vivid = [
    1.2, -0.1, -0.1, 0, 0, //
    -0.1, 1.2, -0.1, 0, 0, //
    -0.1, -0.1, 1.2, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: const ColorFilter.matrix(_vivid),
            inner: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          ),
          child: CustomPaint(
            painter: _LiquidGlassPainter(),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.shortestSide / 2;

    // A faint sheen, brightest where the light comes from.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.5, -0.6),
          radius: 1.1,
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.06),
          ],
        ).createShader(rect),
    );

    // Light caught inside the lower edge.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.3, 1.1),
          radius: 0.7,
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );

    // The rim: bright at the top left, fading, a little light again at the
    // bottom right.
    final rim = radius * 0.06;
    canvas.drawCircle(
      center,
      radius - rim / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rim
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.75),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.35),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_LiquidGlassPainter oldDelegate) => false;
}
