import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:flutter/widgets.dart';

/// Builds with [color], easing from the last one to each new one, e.g. the
/// text or icon of something chosen. Only the colour animates, so what
/// [builder] makes keeps the style it inherits.
class PremiumColor extends StatelessWidget {
  const PremiumColor({super.key, required this.color, required this.builder});

  final Color color;
  final Widget Function(BuildContext context, Color color) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: PremiumMotion.of(context, PremiumMotion.select),
      curve: PremiumMotion.curve,
      builder: (context, value, _) => builder(context, value ?? color),
    );
  }
}
