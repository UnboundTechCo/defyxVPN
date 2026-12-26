import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Brings [child] in once, when it first shows: it fades in and rises [rise]
/// (or grows from [scale]) into its place, [order] steps after the first
/// thing on its page. It never moves [child] out of its place, so at rest
/// the page looks as without it.
class PremiumEntrance extends StatelessWidget {
  const PremiumEntrance({
    super.key,
    required this.child,
    this.order = 0,
    this.rise = 14,
    this.scale = 1,
  });

  final Widget child;
  final int order;

  /// How far below its place [child] starts, before screen scaling.
  final double rise;

  /// How large [child] starts, 1 being its own size.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final delay = PremiumMotion.stagger * order;
    final total = PremiumMotion.of(context, PremiumMotion.enter + delay);
    final start = total == Duration.zero
        ? 0.0
        : delay.inMicroseconds / total.inMicroseconds;
    final rise = this.rise.h;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: PremiumMotion.curve),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * rise),
          child: Transform.scale(scale: scale + (1 - scale) * t, child: child),
        ),
      ),
    );
  }
}
