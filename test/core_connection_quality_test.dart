// The core's verdict on the connection in use, read from its messages.
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_updates_rig.dart';

void main() {
  test('reads the core message, and nothing else', () {
    for (final (word, quality) in [
      ('ok', CoreConnectionQuality.ok),
      ('slow', CoreConnectionQuality.slow),
      ('failing', CoreConnectionQuality.failing),
      ('dead', CoreConnectionQuality.dead),
      ('of a later core', CoreConnectionQuality.unknown),
    ]) {
      expect(
        CoreConnectionQuality.fromMessage('Data: Connection quality: $word'),
        quality,
      );
    }
    expect(CoreConnectionQuality.fromMessage('Data: VPN connected'), isNull);
  });

  final rig = VpnUpdatesRig.install();
  CoreConnectionQuality quality() =>
      rig.container.read(coreConnectionQualityProvider);
  NextConfigReason? offered() =>
      rig.container.read(configNavProvider).offerNext;

  Future<void> connect({int steps = 3, int configs = 5}) async {
    await rig.startConnecting();
    rig.startVpn!.complete();
    for (final message in [
      'Data: Config Numbers: $steps',
      'Data: Config index: 1',
      'Data: Config item: 1/$configs',
      'Data: VPN connected',
    ]) {
      rig.core.success(message);
    }
    await rig.settle();
  }

  test('a slow connection offers the next config, until another', () async {
    await connect();
    rig.core.success('Data: Connection quality: slow');
    await rig.settle();
    expect(quality(), CoreConnectionQuality.slow);
    expect(offered(), NextConfigReason.slow);

    rig.core.success('Data: Config item: 2/5');
    await rig.settle();
    expect(quality(), CoreConnectionQuality.unknown);
    expect(offered(), isNull);
  });

  test('a dead connection offers the next config, until it works', () async {
    await connect();
    rig.core.success('Data: Connection quality: slow');
    rig.core.success('Data: Connection quality: dead');
    await rig.settle();
    expect(offered(), NextConfigReason.dead);

    rig.core.success('Data: Connection quality: ok');
    await rig.settle();
    expect(offered(), isNull);
  });

  test('one that fails the apps offers the next config', () async {
    await connect();
    rig.core.success('Data: Connection quality: failing');
    await rig.settle();
    expect(offered(), NextConfigReason.failing);
  });

  test('without another config there is an offer all the same', () async {
    await connect(steps: 1, configs: 1);
    rig.core.success('Data: Connection quality: dead');
    await rig.settle();
    expect(rig.container.read(configNavProvider).visible, isFalse);
    expect(offered(), NextConfigReason.dead);
  });

  test('a fast connection again takes the offer away', () async {
    await connect();
    rig.core.success('Data: Connection quality: slow');
    rig.core.success('Data: Connection quality: ok');
    await rig.settle();
    expect(offered(), isNull);
  });
}
