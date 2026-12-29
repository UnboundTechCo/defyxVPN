// Which country a connect starts with: the fastest, but not one that just
// failed to connect.
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sorted_methods.dart';
import 'helpers/vpn_harness.dart';

const _asBefore = ['Gold DE', 'Gold NL', 'Gold US'];
const _asNow = ['Gold US', 'Gold DE', 'Gold NL'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;
  late SettingsNotifier settings;

  /// The countries of the first plan, as the next connect tries them.
  List<String> countries() => settings.getPattern().split(',').take(3).toList();

  Future<void> sync(List<String> gold) async {
    h.storage.values[flowLineKey] = jsonEncode(flowlineWithGold(gold));
    await settings.updateSettingsBasedOnFlowLine();
  }

  Future<void> emit(List<String> messages) async {
    for (final message in messages) {
      h.emit('Data: $message');
    }
    await h.settle();
  }

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() async {
    h.reset();
    settings = h.container.read(settingsProvider.notifier);
    settings.noteBestMethods(const []);
    await sync(_asBefore);
    await settings.resetToDefault();
    expect(countries(), _asBefore);
  });

  test('one that failed is last from the next connect on', () async {
    h.setStatus(ConnectionStatus.analyzing);
    await emit([
      'Config label: Gold DE',
      'VPN group failed',
      'Config label: Gold NL',
    ]);
    h.setStatus(ConnectionStatus.connected);
    await emit(['Best methods: Gold NL']);
    expect(countries(), _asBefore);

    h.setStatus(ConnectionStatus.disconnected);
    expect(countries(), ['Gold NL', 'Gold US', 'Gold DE']);

    await settings.resetToDefault();
    expect(countries(), _asBefore);
  });

  test('one that usually connects stays first', () async {
    h.setStatus(ConnectionStatus.analyzing);
    await emit([
      'Config label: Gold DE',
      'VPN group failed',
      'Config label: Gold NL',
    ]);
    h.setStatus(ConnectionStatus.connected);
    await emit(['Best methods: Gold NL,Gold DE']);
    h.setStatus(ConnectionStatus.disconnected);
    expect(countries(), _asBefore);
  });

  test('at the start they are sorted once the flowline is here', () async {
    await sync(_asNow);
    expect(countries(), _asBefore);
    await h.run(h.vpn.initVPN);
    expect(countries(), _asNow);
  });

  test('but not while a connection runs', () async {
    await sync(_asNow);
    h.setStatus(ConnectionStatus.connected);
    await h.run(h.vpn.initVPN);
    expect(countries(), _asBefore);
  });
}
