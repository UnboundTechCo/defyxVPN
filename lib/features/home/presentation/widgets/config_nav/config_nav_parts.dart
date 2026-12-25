import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The config navigator's colours (Figma "Defyx", node 2974-4228).
abstract final class ConfigNavColors {
  static const panel = Color(0x40000000);
  static const track = Color(0x1AFFFFFF);
  static const configZone = Color(0x33FFFFFF);
  static const groupZone = Color(0x54FFFFFF);
  static const thumb = Color(0xFF203332);
  static const action = Color(0xFFB2FFB9);
  static const quiet = Color(0x99FFFFFF);
}

/// The thin track, its colours showing where to let the thumb go: lighter
/// over the zones of a config move, lightest over the next group's.
class ConfigNavTrack extends StatelessWidget {
  const ConfigNavTrack({
    super.key,
    required this.stops,
    required this.thumbWidth,
  });

  final ConfigNavStops stops;

  /// The thumb's middle, which the zones are for, stays half of it clear of
  /// each end of the track.
  final double thumbWidth;

  static Color _colorOf(ConfigMove move) => switch (move) {
    ConfigMove.nextConfig ||
    ConfigMove.previousConfig => ConfigNavColors.configZone,
    ConfigMove.nextGroup ||
    ConfigMove.previousGroup => ConfigNavColors.groupZone,
  };

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3.r),
      child: SizedBox(
        height: 6.r,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final travel = width - thumbWidth;
            // The outer zones reach the ends of the track.
            double left(double at) =>
                at == 0 ? 0 : at * travel + thumbWidth / 2;
            double right(double at) => at == 1 ? 0 : width - left(at);
            return Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: ConfigNavColors.track),
                for (final zone in stops.zones)
                  Positioned(
                    key: ValueKey(zone.move),
                    left: left(zone.from),
                    right: right(zone.to),
                    top: 0,
                    bottom: 0,
                    child: ColoredBox(color: _colorOf(zone.move)),
                  ),
              ],
            );
          },
        ),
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
