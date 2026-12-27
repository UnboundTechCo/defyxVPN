import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:flutter/widgets.dart';

/// Cross-fades from one step of a Premium tab to the next (the plans to a
/// plan's details, say), the new one rising a little into place. Both fill the space given,
/// as [child] alone would. The page leaving takes no taps, focus or
/// screen-reader attention while it fades.
///
/// A new page is one of another type or key than the last.
class PremiumSwitcher extends StatelessWidget {
  const PremiumSwitcher({super.key, required this.child});

  final Widget child;

  static const _rise = Offset(0, 0.015);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: PremiumMotion.of(context, PremiumMotion.page),
      switchInCurve: PremiumMotion.curve,
      switchOutCurve: PremiumMotion.curve,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => _Inert(
        animation: animation,
        child: FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: _rise, end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// [child], which can't be used while it leaves ([animation] runs back).
class _Inert extends AnimatedWidget {
  const _Inert({required Animation<double> animation, required this.child})
    : super(listenable: animation);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final status = (listenable as Animation<double>).status;
    final leaving = status == AnimationStatus.reverse;
    return IgnorePointer(
      ignoring: leaving,
      child: ExcludeFocus(
        excluding: leaving,
        child: ExcludeSemantics(excluding: leaving, child: child),
      ),
    );
  }
}
