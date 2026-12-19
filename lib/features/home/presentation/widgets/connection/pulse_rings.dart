import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:flutter/material.dart';

/// The shield-shaped rings that pulse around the connection button.
class PulseRings extends StatelessWidget {
  const PulseRings({
    super.key,
    required this.animation,
    required this.pulse,
    required this.size,
  });

  /// Drives the rebuilds.
  final Listenable animation;

  /// 0 to 1 and back: how far the rings have grown.
  final Animation<double> pulse;

  /// Side of the largest ring.
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Extra outer ring
            _buildPulseRing(
              opacity: (0.3 * (1 - pulse.value)).clamp(0.02, 0.1),
              scale: 1.1 + (pulse.value * 0.2),
            ),

            // Outer ring
            _buildPulseRing(
              opacity: (0.35 * (1 - pulse.value)).clamp(0.05, 0.15),
              scale: 0.9 + (pulse.value * 0.2),
            ),

            // Middle ring
            _buildPulseRing(
              opacity: (0.32 * (1 - pulse.value * 0.8)).clamp(0.08, 0.25),
              scale: 0.7 + (pulse.value * 0.2),
            ),
            // Inner ring
            _buildPulseRing(
              opacity: (0.4 * (1 - pulse.value * 0.6)).clamp(0.15, 0.3),
              scale: 0.5 + (pulse.value * 0.2),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPulseRing({required double opacity, required double scale}) {
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: AppIcons.shieldAnime(width: size, height: size),
      ),
    );
  }
}
