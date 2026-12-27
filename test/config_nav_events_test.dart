// What the config navigator offers, from the core's progress messages.

import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_position_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/config_position.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_updates_rig.dart';

void main() {
  final rig = VpnUpdatesRig.install();

  ConfigNav nav() => rig.container.read(configNavProvider);
  ConfigPosition position() => rig.container.read(configPositionProvider);

  Future<void> connect(List<String> messages) async {
    await rig.startConnecting();
    rig.startVpn!.complete();
    for (final message in [...messages, 'Data: VPN connected']) {
      rig.core.success(message);
    }
    await rig.settle();
  }

  test('reads which config of the group connected', () async {
    await connect([
      'Data: Config Numbers: 3',
      'Data: Config index: 1',
      'Data: Config item: 2/5',
    ]);

    expect(position(), const ConfigPosition(item: 2, items: 5));
    expect(
      nav(),
      const ConfigNav(
        visible: true,
        waiting: true,
        config: (at: 2, of: 5),
        group: (at: 1, of: 3),
      ),
      reason: 'just connected: nothing to go back to',
    );
  });

  test('the first config of the first group has nothing before it', () async {
    await connect([
      'Data: Config Numbers: 3',
      'Data: Config index: 1',
      'Data: Config item: 1/5',
    ]);

    expect(nav().visible, isTrue);
    expect(nav().canGoBack, isFalse);
  });

  test('just connected to a later group, there is no way back', () async {
    await connect([
      'Data: Config Numbers: 3',
      'Data: Config index: 2',
      'Data: Config item: 1/1',
      'Data: Config history: 0',
    ]);

    expect(nav().visible, isTrue);
    expect(nav().canGoBack, isFalse);
  });

  test('somewhere it was connected before can be gone back to', () async {
    await connect([
      'Data: Config Numbers: 3',
      'Data: Config index: 1',
      'Data: Config item: 0/5',
      'Data: Config history: 1',
    ]);

    expect(position(), const ConfigPosition(item: 0, items: 5, back: 1));
    expect(nav().canGoBack, isTrue);
    expect(nav().config, isNull, reason: 'one the group does not list');

    rig.core.success('Data: Config item: 2/5');
    await rig.settle();
    expect(position().back, 1, reason: 'the config kept the history');
  });

  test('the first config of the first group never goes back', () async {
    // Next config wrapped round to it, so there is a history.
    await connect([
      'Data: Config Numbers: 3',
      'Data: Config index: 1',
      'Data: Config item: 1/5',
      'Data: Config history: 1',
    ]);

    expect(nav().visible, isTrue);
    expect(nav().canGoBack, isFalse);
  });

  test('one group with several configs offers its configs', () async {
    await connect([
      'Data: Config Numbers: 1',
      'Data: Config index: 1',
      'Data: Config item: 1/4',
    ]);

    expect(nav().visible, isTrue);
    expect(nav().canGoBack, isFalse);
  });

  test('one group with one config offers nothing', () async {
    await connect([
      'Data: Config Numbers: 1',
      'Data: Config index: 1',
      'Data: Config item: 1/1',
    ]);

    expect(nav().visible, isFalse);
  });

  test('a core that does not tell the config still offers groups', () async {
    await connect(['Data: Config Numbers: 3', 'Data: Config index: 1']);

    expect(position(), const ConfigPosition());
    expect(nav().visible, isTrue);
    expect(nav().canGoBack, isFalse);
  });

  test('hidden until connected, and a new connect starts over', () async {
    rig.container.read(configPositionProvider.notifier).state =
        const ConfigPosition(item: 3, items: 5);
    await rig.startConnecting();

    expect(position(), const ConfigPosition());
    expect(nav().visible, isFalse);
    rig.startVpn!.complete();
  });
}
