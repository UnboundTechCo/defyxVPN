import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The config navigator's colours (Figma "Defyx", node 2974-4228).
abstract final class ConfigNavColors {
  static const panel = Color(0x40000000);
  static const track = Color(0x1AFFFFFF);
  static const endZone = Color(0x54FFFFFF);
  static const thumb = Color(0xFF203332);
  static const action = Color(0xFFB2FFB9);
  static const quiet = Color(0x99FFFFFF);

  /// A move that can't be made here: PRV at the first config.
  static const off = Color(0x4DFFFFFF);
}

/// The thin track, lighter at each end where sliding makes a group move:
/// the end always, the start when there is somewhere to go back to.
class ConfigNavTrack extends StatelessWidget {
  const ConfigNavTrack({super.key, required this.canGoBack});

  final bool canGoBack;

  /// The share of the track at each end that the group zones take.
  static const endZone = 0.2;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(3.r);
    Widget zone(Alignment alignment) => Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: endZone,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ConfigNavColors.endZone,
            borderRadius: radius,
          ),
        ),
      ),
    );
    return Container(
      height: 6.r,
      decoration: BoxDecoration(
        color: ConfigNavColors.track,
        borderRadius: radius,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (canGoBack) zone(Alignment.centerLeft),
          zone(Alignment.centerRight),
        ],
      ),
    );
  }
}

/// The part that slides: chevrons toward the moves it can make, or a
/// spinner while [busy].
class ConfigNavThumb extends StatelessWidget {
  const ConfigNavThumb({
    super.key,
    required this.width,
    required this.height,
    required this.canGoBack,
    required this.busy,
  });

  final double width;
  final double height;
  final bool canGoBack;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final size = 16.r;
    Widget chevron(IconData icon, Color color) =>
        Icon(icon, size: size, color: color);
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
                  Positioned(
                    left: 0,
                    child: canGoBack
                        ? chevron(Icons.chevron_left_rounded, Colors.white)
                        : chevron(
                            Icons.chevron_right_rounded,
                            Colors.white.withValues(alpha: 0.3),
                          ),
                  ),
                  Positioned(
                    left: 8.r,
                    child: chevron(Icons.chevron_right_rounded, Colors.white),
                  ),
                ],
              ),
            ),
    );
  }
}
