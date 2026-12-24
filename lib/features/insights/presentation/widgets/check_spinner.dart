import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/presentation/widgets/check_mark.dart';
import 'package:defyx_vpn/shared/widgets/low_frame_rate_ticker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// An arc that turns along a [CheckMark]'s circle while the check's answer
/// is on its way. It stands still when the system asks for no motion.
class CheckSpinner extends StatefulWidget {
  const CheckSpinner({super.key, this.still = false});

  /// No animation, as the system asks.
  final bool still;

  @override
  State<CheckSpinner> createState() => _CheckSpinnerState();
}

class _CheckSpinnerState extends State<CheckSpinner>
    with LowFrameRateTickerProviderStateMixin {
  late final AnimationController _turns = AnimationController(
    vsync: lowFrameRateVsync,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(CheckSpinner old) {
    super.didUpdateWidget(old);
    if (old.still != widget.still) _sync();
  }

  void _sync() => widget.still ? _turns.value = 0 : _turns.repeat();

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _turns,
    child: CustomPaint(
      size: Size.square(CheckMark.size.w),
      painter: const _ArcPainter(),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawArc(
      Rect.fromCircle(
        center: size.center(Offset.zero),
        radius: s * CheckMark.radius,
      ),
      -math.pi / 2,
      math.pi * 0.6,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.11
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => false;
}
