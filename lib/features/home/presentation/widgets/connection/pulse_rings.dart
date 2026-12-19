import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

/// The shield-shaped rings that pulse around the connection button: four
/// outlines of the shield, growing and fading in turn.
///
/// They were four Shield.svg pictures, each under an Opacity and a Transform
/// rebuilt every frame: an offscreen layer per ring for the opacity, more for
/// the picture's mask, each up to the widget's full size, at the display's
/// refresh rate for as long as the main screen is open. Costly on the GPU,
/// most of all on Windows. The outline is now stroked directly with the faded
/// colour, which looks the same.
class PulseRings extends StatelessWidget {
  const PulseRings({super.key, required this.pulse, required this.size});

  /// 0 to 1 and back: how far the rings have grown. Repaints the rings.
  final Animation<double> pulse;

  /// Side of the largest ring.
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PulseRingsPainter(pulse),
    );
  }
}

/// The pulse around the shield: four outlines of assets/icons/Shield.svg, as
/// that file draws them (a white stroke at 20% opacity; its masked group is
/// empty), each faded and scaled about the centre.
///
/// Repaints with [pulse] without rebuilding any widget.
class _PulseRingsPainter extends CustomPainter {
  _PulseRingsPainter(this.pulse) : super(repaint: pulse);

  final Animation<double> pulse;

  /// The outline in Shield.svg, in its 102×122 view box.
  static final Path _outline = parseSvgPathData(
    'M50.5576 0.652344C50.8939 0.54856 51.2579 0.566566 51.585 0.705078L100.508 21.4248L100.619 21.4775C101.127 21.7435 101.439 22.2775 101.422 22.8506L101.413 22.9736L94.626 83.3457C94.449 84.9194 93.7039 86.3707 92.5371 87.4307L92.2988 87.6377L51.9531 120.862C51.4339 121.29 50.6995 121.316 50.1533 120.942L50.0469 120.862L9.70117 87.6377C8.4789 86.6311 7.66899 85.2151 7.41699 83.6592L7.37402 83.3457L0.586914 22.9736C0.512821 22.3139 0.880857 21.6837 1.49219 21.4248L50.415 0.705078L50.5576 0.652344Z',
  );
  static const Size _viewBox = Size(102, 122);
  static const double _strokeOpacity = 0.2;

  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final t = pulse.value;
    // Extra outer ring
    _ring(
      canvas,
      size,
      opacity: (0.3 * (1 - t)).clamp(0.02, 0.1),
      scale: 1.1 + t * 0.2,
    );
    // Outer ring
    _ring(
      canvas,
      size,
      opacity: (0.35 * (1 - t)).clamp(0.05, 0.15),
      scale: 0.9 + t * 0.2,
    );
    // Middle ring
    _ring(
      canvas,
      size,
      opacity: (0.32 * (1 - t * 0.8)).clamp(0.08, 0.25),
      scale: 0.7 + t * 0.2,
    );
    // Inner ring
    _ring(
      canvas,
      size,
      opacity: (0.4 * (1 - t * 0.6)).clamp(0.15, 0.3),
      scale: 0.5 + t * 0.2,
    );
  }

  void _ring(
    Canvas canvas,
    Size size, {
    required double opacity,
    required double scale,
  }) {
    // Fitted into [size] and centred, as SvgPicture draws the file, then
    // scaled about the centre.
    final fit = math.min(
      size.width / _viewBox.width,
      size.height / _viewBox.height,
    );
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale * fit)
      ..translate(-_viewBox.width / 2, -_viewBox.height / 2)
      ..drawPath(
        _outline,
        _stroke
          ..color = Colors.white.withValues(alpha: _strokeOpacity * opacity),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PulseRingsPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}
