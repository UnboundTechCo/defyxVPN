import 'dart:ui';

import 'package:flutter/material.dart';

/// See-through frosted glass: what is behind it shows, blurred, under a
/// faint white sheen and a thin light edge (the Defyx Assistant's button,
/// hint and chat).
class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.child,
    this.borderRadius,
    this.circle = false,
    this.tint = 0.08,
    this.shade = 0,
    this.blur = 20,
  });

  final Widget child;

  /// For a rounded rectangle; ignored when [circle].
  final BorderRadius? borderRadius;
  final bool circle;

  /// How white the sheen is, 0 to 1.
  final double tint;

  /// How much it darkens what is behind, 0 to 1: text on it stays readable
  /// over a bright screen.
  final double shade;
  final double blur;

  Color _layer(double sheen) => Color.alphaBlend(
    Colors.white.withValues(alpha: sheen),
    Colors.black.withValues(alpha: shade),
  );

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : borderRadius,
      // Lit from the top left.
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_layer(tint + 0.06), _layer(tint * 0.5)],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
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
