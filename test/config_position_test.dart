import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/features/vpn/domain/config_position.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the config item the core reports', () {
    expect(
      ConfigPosition.parse('Data: Config item: 2/5'),
      const ConfigPosition(item: 2, items: 5),
    );
    expect(
      ConfigPosition.parse('Data: Config item: 0/3'),
      const ConfigPosition(item: 0, items: 3),
    );
  });

  test('ignores every other message', () {
    for (final message in [
      'Data: Config index: 2',
      'Data: Config Numbers: 4',
      'Data: Config item: 2',
      'Data: Config item: a/5',
      'Data: Config item: -1/5',
      'Data: Config item: 1/2/3',
    ]) {
      expect(ConfigPosition.parse(message), isNull, reason: message);
    }
  });

  test('reads how many places the core can go back to', () {
    expect(ConfigPosition.parseBack('Data: Config history: 3'), 3);
    expect(ConfigPosition.parseBack('Data: Config history: 0'), 0);
    for (final message in [
      'Data: Config item: 2/5',
      'Data: Config history: -1',
      'Data: Config history: x',
    ]) {
      expect(ConfigPosition.parseBack(message), isNull, reason: message);
    }
  });

  test('each move calls the core method of its name', () {
    expect(ConfigMove.nextConfig.method, 'nextConfig');
    expect(ConfigMove.previousConfig.method, 'previousConfig');
    // The groups are the core's steps; nextStep is the method older
    // versions of the app called for "next config".
    expect(ConfigMove.nextGroup.method, 'nextStep');
    expect(ConfigMove.previousGroup.method, 'previousStep');
  });
}
