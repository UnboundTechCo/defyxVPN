import 'dart:ui';

import 'package:flutter/material.dart';

/// Frosted glass: what is behind it blurred, under a white veil with a thin
/// light edge (the Defyx Assistant's button, hint and chat).
class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.child,
    this.borderRadius,
    this.circle = false,
    this.tint = 0.2,
    this.blur = 20,
  });

  final Widget child;

  /// For a rounded rectangle; ignored when [circle].
  final BorderRadius? borderRadius;
  final bool circle;

  /// How white the veil is, 0 to 1.
  final double tint;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : borderRadius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: tint + 0.06),
          Colors.white.withValues(alpha: tint),
        ],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
    );
    final glass = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: DecoratedBox(decoration: decoration, child: child),
    );
    return circle
        ? ClipOval(child: glass)
        : ClipRRect(
            borderRadius: borderRadius ?? BorderRadius.zero,
            child: glass,
          );
  }
}
