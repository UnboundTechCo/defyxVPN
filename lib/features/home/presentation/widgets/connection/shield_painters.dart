import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';
import 'dart:math' as math;

class SvgShieldClipper extends CustomClipper<Path> {
  final double size;

  const SvgShieldClipper({required this.size});

  @override
  Path getClip(Size clipSize) {
    const String svgPathData =
        "M51.39 1.16517L100.313 21.8855C100.72 22.0581 100.966 22.4781 100.917 22.918L94.1288 83.2901C93.9546 84.8395 93.1841 86.2602 91.9806 87.2513L51.6357 120.476C51.2665 120.781 50.7336 120.781 50.3643 120.476L10.0194 87.2513C8.8159 86.2602 8.04544 84.8395 7.87124 83.2901L1.08337 22.918C1.03392 22.4781 1.27953 22.0581 1.68712 21.8855L50.61 1.16517C50.8593 1.0596 51.1407 1.0596 51.39 1.16517Z";

    final path = parseSvgPathData(svgPathData);

    // Get the exact bounds of the SVG path
    final bounds = path.getBounds();

    // Calculate the scale to fit exactly within clipSize (no reduction)
    final scaleX = clipSize.width / bounds.width;
    final scaleY = clipSize.height / bounds.height;

    // Use uniform scaling to maintain the shield shape
    final scale = math.min(scaleX, scaleY);

    // Center the scaled path
    final scaledWidth = bounds.width * scale;
    final scaledHeight = bounds.height * scale;
    final offsetX = (clipSize.width - scaledWidth) / 2;
    final offsetY = (clipSize.height - scaledHeight) / 2;

    // Transform the path
    final matrix4 = Matrix4.identity()
      ..translateByDouble(
        offsetX - (bounds.left * scale),
        offsetY - (bounds.top * scale),
        0,
        1,
      )
      // The old scale(scale, scale) also scaled z by the first factor.
      ..scaleByDouble(scale, scale, scale, 1);

    return path.transform(matrix4.storage);
  }

  @override
  bool shouldReclip(covariant SvgShieldClipper oldClipper) {
    return oldClipper.size != size;
  }
}

class ShieldLoadingPainter extends CustomPainter {
  final double progress;
  final double size;

  ShieldLoadingPainter({required this.progress, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    const String svgPathData =
        "M51.39 1.16517L100.313 21.8855C100.72 22.0581 100.966 22.4781 100.917 22.918L94.1288 83.2901C93.9546 84.8395 93.1841 86.2602 91.9806 87.2513L51.6357 120.476C51.2665 120.781 50.7336 120.781 50.3643 120.476L10.0194 87.2513C8.8159 86.2602 8.04544 84.8395 7.87124 83.2901L1.08337 22.918C1.03392 22.4781 1.27953 22.0581 1.68712 21.8855L50.61 1.16517C50.8593 1.0596 51.1407 1.0596 51.39 1.16517Z";

    final path = parseSvgPathData(svgPathData);
    final bounds = path.getBounds();

    // Scale and center the path - exactly match the ClipPath calculation
    final scaleX = canvasSize.width / bounds.width;
    final scaleY = canvasSize.height / bounds.height;
    final scale = math.min(scaleX, scaleY);

    final scaledWidth = bounds.width * scale;
    final scaledHeight = bounds.height * scale;
    final offsetX = (canvasSize.width - scaledWidth) / 2;
    final offsetY = (canvasSize.height - scaledHeight) / 2;

    final matrix4 = Matrix4.identity()
      ..translateByDouble(
        offsetX - (bounds.left * scale),
        offsetY - (bounds.top * scale),
        0,
        1,
      )
      // The old scale(scale, scale) also scaled z by the first factor.
      ..scaleByDouble(scale, scale, scale, 1);

    final transformedPath = path.transform(matrix4.storage);

    // Create gradient paint for loading effect
    final sweepGradient = SweepGradient(
      center: Alignment.center,
      startAngle: 0,
      endAngle: 2 * math.pi,
      colors: [
        Colors.transparent,
        Colors.transparent,
        Colors.white.withValues(alpha: 0.8),
        Colors.white,
        Colors.white.withValues(alpha: 0.8),
        Colors.transparent,
        Colors.transparent,
      ],
      stops: const [0.0, 0.3, 0.45, 0.5, 0.55, 0.7, 1.0],
      transform: GradientRotation(progress * 2 * math.pi),
    );

    final paint = Paint()
      ..shader = sweepGradient.createShader(
        Rect.fromLTWH(0, 0, canvasSize.width, canvasSize.height),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(transformedPath, paint);
  }

  @override
  bool shouldRepaint(covariant ShieldLoadingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
