import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One thin bar per story at the top (Figma "Story#1–#5"): the ones before
/// [index] full, the one at [index] filling with [progress], the rest empty.
class StoryProgressBars extends StatelessWidget {
  const StoryProgressBars({
    super.key,
    required this.count,
    required this.index,
    required this.progress,
  });

  final int count;
  final int index;
  final Animation<double> progress;

  static const Color _track = Color(0x33FFFFFF);
  static const Color _fill = Color(0xFFEDEDED);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(width: 7.w),
          Expanded(
            child: i == index
                ? AnimatedBuilder(
                    animation: progress,
                    builder: (context, _) => _Bar(filled: progress.value),
                  )
                : _Bar(filled: i < index ? 1 : 0),
          ),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.filled});

  final double filled;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(25.r);
    return Container(
      height: 3.h,
      decoration: BoxDecoration(
        color: StoryProgressBars._track,
        borderRadius: radius,
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: filled.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: StoryProgressBars._fill,
            borderRadius: radius,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
