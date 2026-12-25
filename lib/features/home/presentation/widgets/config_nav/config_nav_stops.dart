import 'package:defyx_vpn/features/vpn/domain/config_move.dart';

/// A place the config navigator's thumb comes to rest: [at] is a share of
/// its travel along the track, 0 at the start and 1 at the end. Every stop
/// but home makes its [move].
typedef ConfigNavStop = ({double at, ConfigMove? move});

/// The navigator's stops, where the design has them (Figma "NavMenu v2 -
/// Control (Opened)"): home, a little in from the start, then the next
/// config and at the end the next group. With somewhere to go back to, the
/// previous config is at the start; without, the thumb goes no further back
/// than home. There is no way back to the previous group.
class ConfigNavStops {
  const ConfigNavStops({required this.canGoBack});

  final bool canGoBack;

  /// Where the thumb waits.
  static const double home = 0.185;

  /// Where the next config is: under the word CONFIG.
  static const double nextConfig = 0.66;

  /// From here to the end, letting go is the next group: the light end of
  /// the track.
  static const double groupFrom = 0.9;

  static const List<ConfigNavStop> _forward = [
    (at: home, move: null),
    (at: nextConfig, move: ConfigMove.nextConfig),
    (at: 1, move: ConfigMove.nextGroup),
  ];

  static const List<ConfigNavStop> _both = [
    (at: 0, move: ConfigMove.previousConfig),
    ..._forward,
  ];

  /// The stops in track order.
  List<ConfigNavStop> get all => canGoBack ? _both : _forward;

  /// How far back the thumb can be dragged.
  double get start => all.first.at;

  /// The moves offered, in track order.
  Iterable<ConfigMove> get moves => all.map((stop) => stop.move).nonNulls;

  /// Where the thumb comes to rest when let go at [at]: the group's stop
  /// from [groupFrom] on, before that the nearest other one. A [fling] (1
  /// toward the end, -1 toward the start) that would leave it at home
  /// carries it to the next stop that way.
  ConfigNavStop settle(double at, {int fling = 0}) {
    final stops = all;
    if (at >= groupFrom) return stops.last;
    var index = 0;
    for (var i = 1; i < stops.length - 1; i++) {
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
