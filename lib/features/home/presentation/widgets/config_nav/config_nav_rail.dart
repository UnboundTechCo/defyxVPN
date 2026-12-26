import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_bubble.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_labels.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How the config navigator's slider looks: the words, the track under them,
/// the thumb where [progress] has it and, over them all, the bubble with
/// [count].
class ConfigNavRail extends StatelessWidget {
  const ConfigNavRail({
    super.key,
    required this.stops,
    required this.progress,
    required this.travel,
    required this.busy,
    required this.count,
    required this.textDirection,
  });

  final ConfigNavStops stops;

  /// The thumb's place, a share of its [travel].
  final Animation<double> progress;
  final double travel;
  final bool busy;

  /// What the bubble says with the thumb where it is now.
  final ConfigNavCount? Function() count;

  /// The locale's, for the words.
  final TextDirection textDirection;

  static double get height => 52.r;
  static double get thumbWidth => 64.r;
  static double get thumbHeight => 26.r;
  static double get _trackCenter => 31.r;
  static double get _thumbCenter => 29.5.r;

  @override
  Widget build(BuildContext context) => Stack(
    // The bubble is over the panel.
    clipBehavior: Clip.none,
    children: [
      Positioned(
        top: 12.r,
        left: 0,
        right: 0,
        child: ConfigNavLabels(
          canGoBack: stops.canGoBack,
          thumbLeft: ConfigNavStops.home * travel,
          thumbWidth: thumbWidth,
          afterConfig: (1 - ConfigNavStops.nextConfig) * travel,
          textDirection: textDirection,
        ),
      ),
      Positioned(
        top: _trackCenter - 3.r,
        left: 0,
        right: 0,
        child: ConfigNavTrack(thumbWidth: thumbWidth),
      ),
      AnimatedBuilder(
        animation: progress,
        builder: (context, child) => Positioned(
          left: progress.value * travel,
          top: _thumbCenter - thumbHeight / 2,
          child: child!,
        ),
        child: ConfigNavThumb(
          width: thumbWidth,
          height: thumbHeight,
          busy: busy,
        ),
      ),
      AnimatedBuilder(
        animation: progress,
        builder: (context, _) => Positioned(
          left: progress.value * travel + thumbWidth / 2,
          bottom: height + 4.r,
          child: FractionalTranslation(
            translation: const Offset(-0.5, 0),
            child: ConfigNavBubble(count: count()),
          ),
        ),
      ),
    ],
  );
}
