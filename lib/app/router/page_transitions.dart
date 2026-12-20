import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:defyx_vpn/app/router/dpad_shell_page.dart';

enum SlideDirection { leftToRight, rightToLeft }

Widget _buildSlideTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
  SlideDirection direction,
) {
  const curve = Curves.fastOutSlowIn;

  final Offset beginOffset, endOffset;
  if (direction == SlideDirection.rightToLeft) {
    beginOffset = const Offset(1.0, 0.0);
    endOffset = const Offset(-1.0, 0.0);
  } else {
    beginOffset = const Offset(-1.0, 0.0);
    endOffset = const Offset(1.0, 0.0);
  }

  final slideAnimation = animation.drive(
    Tween(begin: beginOffset, end: Offset.zero).chain(CurveTween(curve: curve)),
  );

  final slideOutAnimation = secondaryAnimation.drive(
    Tween(begin: Offset.zero, end: endOffset).chain(CurveTween(curve: curve)),
  );

  final fadeAnimation = animation.drive(
    Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: curve)),
  );

  final fadeOutAnimation = secondaryAnimation.drive(
    Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: curve)),
  );

  return Stack(
    children: [
      Transform.translate(
        offset: slideOutAnimation.value,
        child: Opacity(
          opacity: fadeOutAnimation.value,
          child: const SizedBox.shrink(),
        ),
      ),
      Transform.translate(
        offset: slideAnimation.value,
        child: Opacity(opacity: fadeAnimation.value, child: child),
      ),
    ],
  );
}

/// A page in the shell that appears at once, without sliding.
CustomTransitionPage<void> createInstantPage(Widget child, LocalKey key) {
  return DpadShellPage<void>(
    key: key,
    child: child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        child,
  );
}

CustomTransitionPage<void> createPageAnimation(
  Widget child,
  LocalKey key,
  SlideDirection direction,
) {
  // DpadShellPage lets D-pad focus move from the page to the nav bar.
  return DpadShellPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        _buildSlideTransition(
          context,
          animation,
          secondaryAnimation,
          child,
          direction,
        ),
  );
}
