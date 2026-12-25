import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('with nowhere to go back to', () {
    const stops = ConfigNavStops(canGoBack: false);

    test('waits at the start and offers only the forward moves', () {
      expect(stops.home, 0);
      expect(stops.moves, [ConfigMove.nextConfig, ConfigMove.nextGroup]);
      expect(stops.stopOf(ConfigMove.previousConfig), isNull);
      expect(stops.stopOf(ConfigMove.previousGroup), isNull);
    });

    test('rests at the nearest stop', () {
      expect(stops.settle(0.2).move, isNull);
      expect(stops.settle(0.3).move, ConfigMove.nextConfig);
      expect(stops.settle(0.7).move, ConfigMove.nextConfig);
      expect(stops.settle(0.8).move, ConfigMove.nextGroup);
    });

    test('a fling from home goes one stop its way', () {
      expect(stops.settle(0.1, fling: 1).move, ConfigMove.nextConfig);
      expect(stops.settle(0.1, fling: -1).move, isNull);
      expect(stops.settle(0.6, fling: 1).move, ConfigMove.nextConfig);
    });
  });

  group('with somewhere to go back to', () {
    const stops = ConfigNavStops(canGoBack: true);

    test('waits a third along, with only the previous config before it', () {
      expect(stops.home, 1 / 3);
      expect(stops.moves, [
        ConfigMove.previousConfig,
        ConfigMove.nextConfig,
        ConfigMove.nextGroup,
      ]);
      expect(stops.stopOf(ConfigMove.previousGroup), isNull);
      expect(stops.stopOf(ConfigMove.previousConfig), 0);
      expect(stops.stopOf(ConfigMove.nextConfig), 2 / 3);
      expect(stops.stopOf(ConfigMove.nextGroup), 1);
    });

    test('rests at the nearest stop', () {
      expect(stops.settle(0.1).move, ConfigMove.previousConfig);
      expect(stops.settle(0.3).move, isNull);
      expect(stops.settle(0.45).move, isNull);
      expect(stops.settle(0.6).move, ConfigMove.nextConfig);
      expect(stops.settle(0.95).move, ConfigMove.nextGroup);
    });

    test('a fling from home goes one stop its way', () {
      expect(stops.settle(1 / 3, fling: 1).move, ConfigMove.nextConfig);
      expect(stops.settle(1 / 3, fling: -1).move, ConfigMove.previousConfig);
    });
  });

  for (final canGoBack in [false, true]) {
    test('letting go in a zone makes its move'
        '${canGoBack ? ', with PRV' : ''}', () {
      final stops = ConfigNavStops(canGoBack: canGoBack);
      expect(stops.zones.map((zone) => zone.move), stops.moves);
      for (final zone in stops.zones) {
        for (final at in [zone.from + 0.01, zone.to - 0.01]) {
          expect(stops.settle(at).move, zone.move, reason: '$at');
        }
      }
    });
  }
}
