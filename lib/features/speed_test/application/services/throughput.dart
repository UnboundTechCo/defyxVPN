import 'dart:math';

import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';

/// What one direction carried and when, and the speed that follows from it.
class Throughput {
  static const Duration _second = Duration(seconds: 1);

  final List<_Load> _loads = [];
  Duration? _start;
  Duration _end = Duration.zero;

  /// From the first to the last thing that was carried.
  Duration get time => _end - (_start ?? _end);

  /// [bytes] arrived at [at].
  void arrived(int bytes, Duration at) => carried(bytes, from: at, to: at);

  /// [bytes] were on their way from [from] until [to].
  void carried(int bytes, {required Duration from, required Duration to}) {
    _loads.add(_Load(bytes, from, to));
    if (_start == null || from < _start!) _start = from;
    if (to > _end) _end = to;
  }

  /// The speed in Mbps to show for the time up to [until], or up to the end:
  /// the average over the last half of it. Over a long round trip the
  /// connections still speed up then, so a faster last second counts instead.
  double speed({Duration? until}) {
    final start = _start;
    if (start == null) return 0;
    final end = until ?? _end;
    final half = average(start + (end - start) ~/ 2, end);
    return end - start > _second
        ? max(half, average(end - _second, end))
        : half;
  }

  /// The average in Mbps between two moments.
  double average(Duration from, Duration to) {
    final micros = (to - from).inMicroseconds;
    if (micros <= 0) return 0;
    final bytes = _loads.fold(0.0, (sum, load) => sum + load.within(from, to));
    // bits per microsecond == megabits per second
    return bytes * SpeedMeasurementConfig.transferOverhead * 8 / micros;
  }
}

class _Load {
  const _Load(this.bytes, this.from, this.to);

  final int bytes;
  final Duration from;
  final Duration to;

  /// The bytes of this load that fall between two moments, as if it had been
  /// carried evenly.
  double within(Duration start, Duration end) {
    if (from == to) return to > start && to <= end ? bytes.toDouble() : 0;
    final shared =
        min(to.inMicroseconds, end.inMicroseconds) -
        max(from.inMicroseconds, start.inMicroseconds);
    return shared <= 0 ? 0 : bytes * shared / (to - from).inMicroseconds;
  }
}
