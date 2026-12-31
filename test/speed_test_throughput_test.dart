import 'package:defyx_vpn/features/speed_test/application/services/throughput.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const step = Duration(milliseconds: 100);
  // 1.005 is what the headers add; see SpeedMeasurementConfig.
  Matcher mbps(double value) => closeTo(value * 1.005, value * 0.02);

  Duration ms(int milliseconds) => Duration(milliseconds: milliseconds);

  /// Data arriving at [rate] Mbps from [from] until [to], in small chunks.
  void arrive(Throughput throughput, double rate, Duration from, Duration to) {
    final bytes = (rate * step.inMicroseconds / 8).round();
    for (var at = from + step; at <= to; at += step) {
      throughput.arrived(bytes, at);
    }
  }

  test('nothing carried is no speed', () {
    expect(Throughput().speed(), 0);
    expect(Throughput().time, Duration.zero);
  });

  test('the speed is the average over the last half of the time', () {
    final throughput = Throughput()..arrived(1, Duration.zero);
    // Speeding up for three seconds, then steady with a dip.
    arrive(throughput, 5, Duration.zero, ms(1500));
    arrive(throughput, 20, ms(1500), ms(3000));
    arrive(throughput, 50, ms(3000), ms(4500));
    arrive(throughput, 30, ms(4500), ms(6000));

    expect(throughput.time, ms(6000));
    expect(throughput.speed(), mbps(40));
  });

  test('a faster last second counts instead', () {
    final throughput = Throughput()..arrived(1, Duration.zero);
    arrive(throughput, 10, Duration.zero, ms(5000));
    arrive(throughput, 40, ms(5000), ms(6000));

    expect(throughput.speed(), mbps(40));
  });

  test('a test shorter than a second goes by its half', () {
    final throughput = Throughput()..arrived(1, Duration.zero);
    arrive(throughput, 100, Duration.zero, ms(400));
    arrive(throughput, 300, ms(400), ms(800));

    expect(throughput.speed(), mbps(300));
  });

  test('a piece counts evenly over its way', () {
    final throughput = Throughput()
      ..carried(1000000, from: Duration.zero, to: ms(1000));

    expect(throughput.average(Duration.zero, ms(1000)), mbps(8));
    expect(throughput.average(ms(250), ms(750)), mbps(8));
    expect(throughput.average(ms(500), ms(1500)), mbps(4));
    expect(throughput.average(ms(1000), ms(2000)), 0);
  });

  test('pieces on several connections add up, until the first runs dry', () {
    final throughput = Throughput()
      ..carried(1000000, from: Duration.zero, to: ms(2000))
      ..carried(3000000, from: Duration.zero, to: ms(4000));

    expect(throughput.speed(until: ms(2000)), mbps(10));
    // Without that moment, the second half has one connection only.
    expect(throughput.speed(), mbps(6));
  });

  test('an average over no time is no speed', () {
    final throughput = Throughput()..arrived(1000, ms(5));
    expect(throughput.average(ms(5), ms(5)), 0);
    expect(throughput.speed(), 0);
  });
}
