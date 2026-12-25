import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The config navigator's colours (Figma "Defyx", node 2974-4228).
abstract final class ConfigNavColors {
  static const panel = Color(0x40000000);
  static const trackStart = Color(0x13FFFFFF);
  static const trackEnd = Color(0x26FFFFFF);

  /// Over the track, at its end.
  static const groupZone = Color(0x39FFFFFF);
  static const thumb = Color(0xFF203332);
  static const action = Color(0xFFB2FFB9);
  static const quiet = Color(0x99FFFFFF);
  static const bubble = Colors.white;
  static const bubbleText = Color(0xFF1E8569);
}

/// The thin track, its colours showing where to let the thumb go: brighter
/// toward the end, and lightest where it is the next group's.
class ConfigNavTrack extends StatelessWidget {
  const ConfigNavTrack({super.key, required this.thumbWidth});

  /// The thumb's middle, which the light end is for, stays half of it clear
  /// of the end of the track.
  final double thumbWidth;

  static const groupZoneKey = ValueKey('config-nav-group-zone');

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(3.r);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: 6.r,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final travel = constraints.maxWidth - thumbWidth;
            return GradientBox(
              gradient: const LinearGradient(
                colors: [ConfigNavColors.trackStart, ConfigNavColors.trackEnd],
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  key: groupZoneKey,
                  width:
                      (1 - ConfigNavStops.groupFrom) * travel + thumbWidth / 2,
                  decoration: BoxDecoration(
                    color: ConfigNavColors.groupZone,
                    borderRadius: radius,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The part that slides: chevrons toward the end, or a spinner while [busy].
class ConfigNavThumb extends StatelessWidget {
  const ConfigNavThumb({
    super.key,
    required this.width,
    required this.height,
    required this.busy,
  });

  final double width;
  final double height;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final size = 16.r;
    Widget chevron(Color color) =>
        Icon(Icons.chevron_right_rounded, size: size, color: color);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ConfigNavColors.thumb,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: busy
          ? SizedBox.square(
              dimension: 12.r,
              child: const CircularProgressIndicator(
                strokeWidth: 1.6,
                color: Colors.white,
              ),
            )
          : SizedBox(
              width: size + 8.r,
              height: size,
              child: Stack(
                children: [
                  chevron(Colors.white.withValues(alpha: 0.3)),
                  Positioned(left: 8.r, child: chevron(Colors.white)),
                ],
              ),
            ),
    );
  }
}
