import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A thin circle that draws a tick in itself as [ticked] turns true, the
/// [delay]-th part of the way into its animation, so a list ticks in turn.
/// With [dash] it holds a dash until then: there is no answer.
class CheckMark extends StatelessWidget {
  const CheckMark({
    super.key,
    required this.ticked,
    required this.color,
    this.dash = false,
    this.delay = 0,
    this.still = false,
  });

  final bool ticked;
  final Color color;
  final bool dash;

  /// From 0 to 1: how much of the animation passes before the tick starts.
  final double delay;

  /// No animation, as the system asks.
  final bool still;

  static const double size = 16;

  /// The circle's radius, as a part of [size].
  static const double radius = 0.46;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: ticked ? 1 : 0),
      duration: still ? Duration.zero : const Duration(milliseconds: 700),
      curve: Interval(delay.clamp(0.0, 0.6), 1, curve: Curves.easeOutCubic),
      builder: (context, progress, _) => CustomPaint(
        size: Size.square(size.w),
        painter: _CheckPainter(progress: progress, color: color, dash: dash),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.progress,
    required this.color,
    required this.dash,
  });

  final double progress;
  final Color color;
  final bool dash;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawCircle(size.center(Offset.zero), s * CheckMark.radius, paint);
    if (progress <= 0) {
      if (dash) {
        canvas.drawLine(
          Offset(s * 0.34, s * 0.5),
          Offset(s * 0.66, s * 0.5),
          paint,
        );
      }
      return;
    }
    // The tick's two strokes, the short one first.
    final a = Offset(s * 0.31, s * 0.51);
    final b = Offset(s * 0.44, s * 0.64);
    final c = Offset(s * 0.69, s * 0.38);
    final first = (a - b).distance;
    final total = first + (b - c).distance;
    final drawn = progress * total;
    final path = Path()..moveTo(a.dx, a.dy);
    if (drawn <= first) {
      final t = drawn / first;
      path.lineTo(lerpDouble(a.dx, b.dx, t)!, lerpDouble(a.dy, b.dy, t)!);
    } else {
      final t = (drawn - first) / (total - first);
      path
        ..lineTo(b.dx, b.dy)
        ..lineTo(lerpDouble(b.dx, c.dx, t)!, lerpDouble(b.dy, c.dy, t)!);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress || old.color != color || old.dash != dash;
}
