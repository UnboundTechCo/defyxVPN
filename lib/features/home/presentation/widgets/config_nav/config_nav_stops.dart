import 'package:defyx_vpn/features/vpn/domain/config_move.dart';

/// A place the config navigator's thumb comes to rest: [at] is a share of
/// its travel along the track, 0 at the start and 1 at the end. Every stop
/// but home makes its [move].
typedef ConfigNavStop = ({double at, ConfigMove? move});

/// The part of the travel, [from] to [to], where letting the thumb go makes
/// [move].
typedef ConfigNavZone = ({double from, double to, ConfigMove move});

/// The navigator's stops, evenly spread: home, then the next config and at
/// the end the next group. With somewhere to go back to, the previous
/// config comes before home. There is no way back to the previous group.
class ConfigNavStops {
  const ConfigNavStops({required this.canGoBack});

  final bool canGoBack;

  static const List<ConfigNavStop> _forward = [
    (at: 0, move: null),
    (at: 1 / 2, move: ConfigMove.nextConfig),
    (at: 1, move: ConfigMove.nextGroup),
  ];

  static const List<ConfigNavStop> _both = [
    (at: 0, move: ConfigMove.previousConfig),
    (at: 1 / 3, move: null),
    (at: 2 / 3, move: ConfigMove.nextConfig),
    (at: 1, move: ConfigMove.nextGroup),
  ];

  /// The stops in track order.
  List<ConfigNavStop> get all => canGoBack ? _both : _forward;

  /// Where the thumb waits.
  double get home => all.firstWhere((stop) => stop.move == null).at;

  /// The moves offered, in track order.
  Iterable<ConfigMove> get moves => all.map((stop) => stop.move).nonNulls;

  /// Where to let go for each move, in track order: up to halfway to the
  /// stops beside its own, as [settle] has it.
  Iterable<ConfigNavZone> get zones sync* {
    final stops = all;
    for (final (i, stop) in stops.indexed) {
      final move = stop.move;
      if (move == null) continue;
      yield (
        from: i == 0 ? 0 : (stops[i - 1].at + stop.at) / 2,
        to: i == stops.length - 1 ? 1 : (stop.at + stops[i + 1].at) / 2,
        move: move,
      );
    }
  }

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
