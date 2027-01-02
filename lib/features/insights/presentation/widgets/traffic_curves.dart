import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/domain/live_data.dart';
import 'package:defyx_vpn/features/insights/domain/traffic.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

/// Two smooth curves over the latest steps, the newest step on the right:
/// what was sent and what was received, on one scale. Steps still to come
/// are flat.
class TrafficCurves extends CustomPainter {
  const TrafficCurves(
    this.steps, {
    this.upColor = InsightsStyle.upload,
    this.downColor = InsightsStyle.download,
  });

  final List<Traffic> steps;
  final Color upColor;
  final Color downColor;

  static const double _line = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final most = steps.fold(0, (m, s) => math.max(m, math.max(s.up, s.down)));
    final missing = LiveData.stepCount - steps.length;
    final height = size.height - _line;
    void draw(Color color, int Function(Traffic) of) {
      Offset at(int i) {
        final value = i < missing ? 0 : of(steps[i - missing]);
        final share = most == 0 ? 0.0 : value / most;
        return Offset(
          i * size.width / (LiveData.stepCount - 1),
          _line / 2 + height * (1 - share),
        );
      }

      final path = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i < LiveData.stepCount; i++) {
        // Level at each step, so a curve never swings past one.
        final from = at(i - 1);
        final to = at(i);
        final middle = (from.dx + to.dx) / 2;
        path.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line
          ..color = color,
      );
    }

    draw(downColor, (s) => s.down);
    draw(upColor, (s) => s.up);
  }

  @override
  bool shouldRepaint(TrafficCurves oldDelegate) =>
      !listEquals(steps, oldDelegate.steps) ||
      upColor != oldDelegate.upColor ||
      downColor != oldDelegate.downColor;
}
