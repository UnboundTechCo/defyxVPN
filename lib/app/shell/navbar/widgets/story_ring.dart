import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The ring around the info button while a story waits (Figma "NavMenu v2
/// - Has active story"): a 3px gradient line, solid; dashed and turning
/// while the stories open ("… (Opening)").
class StoryRing extends StatefulWidget {
  const StoryRing({super.key, required this.size, this.opening = false});

  final double size;
  final bool opening;

  static const colors = [
    Color(0xFFBD1396),
    Color(0xFFDE7622),
    Color(0xFFFFCB00),
  ];

  @override
  State<StoryRing> createState() => _StoryRingState();
}

class _StoryRingState extends State<StoryRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(StoryRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.opening != widget.opening) _sync();
  }

  void _sync() => widget.opening ? _turn.repeat() : _turn.stop();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _turn,
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: StoryRingPainter(dashed: widget.opening, turn: _turn.value),
        ),
      ),
    );
  }
}

class StoryRingPainter extends CustomPainter {
  const StoryRingPainter({required this.dashed, this.turn = 0});

  final bool dashed;

  /// How far the dashed ring has turned, 0 to 1.
  final double turn;

  static const double stroke = 3;
  static const double dash = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: StoryRing.colors,
      ).createShader(rect);
    // Inside the bounds, as Figma's inside stroke.
    final center = rect.center;
    if (!dashed) {
      canvas.drawCircle(center, (size.width - stroke) / 2, paint);
      return;
    }
    paint.strokeCap = StrokeCap.round;
    final radius = (size.width - stroke) / 2;
    final circle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(turn * 2 * math.pi);
    canvas.translate(-center.dx, -center.dy);
    for (final metric in circle.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 2 * dash) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(StoryRingPainter old) =>
      old.dashed != dashed || old.turn != turn;
}
