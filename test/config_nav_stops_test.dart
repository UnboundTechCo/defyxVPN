import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const home = ConfigNavStops.home;

  for (final canGoBack in [false, true]) {
    group(canGoBack ? 'with PRV' : 'without PRV', () {
      final stops = ConfigNavStops(canGoBack: canGoBack);

      test('waits at home, with the onward moves after it', () {
        expect(stops.settle(home).move, isNull);
        expect(stops.settle(home).at, home);
        expect(stops.stopOf(ConfigMove.nextConfig), greaterThan(home));
        expect(stops.stopOf(ConfigMove.nextGroup), 1);
        expect(stops.stopOf(ConfigMove.previousGroup), isNull);
      });

      test('is the next config from halfway up to the light end', () {
        expect(stops.settle(0.4).move, isNull);
        expect(stops.settle(0.45).move, ConfigMove.nextConfig);
        expect(
          stops.settle(ConfigNavStops.groupFrom - 0.01).move,
          ConfigMove.nextConfig,
        );
      });

      test('is the next group over the light end', () {
        expect(
          stops.settle(ConfigNavStops.groupFrom).move,
          ConfigMove.nextGroup,
        );
        expect(stops.settle(1).move, ConfigMove.nextGroup);
      });

      test('a fling onward from home is the next config', () {
        expect(stops.settle(0.2, fling: 1).move, ConfigMove.nextConfig);
        expect(stops.settle(0.6, fling: 1).move, ConfigMove.nextConfig);
      });
    });
  }

  test('without PRV nothing comes before home', () {
    const stops = ConfigNavStops(canGoBack: false);
    expect(stops.start, home);
    expect(stops.moves, [ConfigMove.nextConfig, ConfigMove.nextGroup]);
    expect(stops.stopOf(ConfigMove.previousConfig), isNull);
    expect(stops.settle(home, fling: -1).move, isNull);
  });

  test('with PRV the previous config is at the start', () {
    const stops = ConfigNavStops(canGoBack: true);
    expect(stops.start, 0);
    expect(stops.moves, [
      ConfigMove.previousConfig,
      ConfigMove.nextConfig,
      ConfigMove.nextGroup,
    ]);
    expect(stops.settle(0.05).move, ConfigMove.previousConfig);
    expect(stops.settle(0.15).move, isNull);
    expect(stops.settle(home, fling: -1).move, ConfigMove.previousConfig);
  });
}
