import 'package:defyx_vpn/features/vpn/domain/config_move.dart';

/// A place the config navigator's thumb comes to rest: [at] is a share of
/// its travel along the track, 0 at the start and 1 at the end. Every stop
/// but home makes its [move].
typedef ConfigNavStop = ({double at, ConfigMove? move});

/// The navigator's stops. A short slide right is the next config and a
/// slide to the end the next group; with somewhere to go back to, the thumb
/// waits in the middle and the left side mirrors it.
class ConfigNavStops {
  const ConfigNavStops({required this.canGoBack});

  final bool canGoBack;

  static const List<ConfigNavStop> _forward = [
    (at: 0.0, move: null),
    (at: 0.5, move: ConfigMove.nextConfig),
    (at: 1.0, move: ConfigMove.nextGroup),
  ];

  static const List<ConfigNavStop> _both = [
    (at: 0.0, move: ConfigMove.previousGroup),
    (at: 0.25, move: ConfigMove.previousConfig),
    (at: 0.5, move: null),
    (at: 0.75, move: ConfigMove.nextConfig),
    (at: 1.0, move: ConfigMove.nextGroup),
  ];

  /// The stops in track order.
  List<ConfigNavStop> get all => canGoBack ? _both : _forward;

  /// Where the thumb waits.
  double get home => canGoBack ? 0.5 : 0.0;

  /// The moves offered, in track order.
  Iterable<ConfigMove> get moves => all.map((stop) => stop.move).nonNulls;

  /// Where the thumb comes to rest when let go at [at]: the nearest stop.
  /// A [fling] (1 toward the end, -1 toward the start) that would leave it
  /// at home carries it to the next stop that way.
  ConfigNavStop settle(double at, {int fling = 0}) {
    final stops = all;
    var index = 0;
    for (var i = 1; i < stops.length; i++) {
      if ((stops[i].at - at).abs() < (stops[index].at - at).abs()) index = i;
    }
    if (stops[index].move == null && fling != 0) {
      index = (index + fling.sign).clamp(0, stops.length - 1);
    }
    return stops[index];
  }

  /// The stop of [move]; null when it isn't offered.
  double? stopOf(ConfigMove move) {
    for (final stop in all) {
      if (stop.move == move) return stop.at;
    }
    return null;
  }
}
