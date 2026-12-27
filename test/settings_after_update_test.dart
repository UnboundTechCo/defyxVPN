// Settings as the released 6.9.2 saved them, read after the update: a list
// the user sorted stays as it is, the others get the app's order.
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/sorted_methods.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// The methods for the next connect, in order, with the settings [saved]
  /// and a server that says which countries are the fastest.
  Future<List<String>> methodsWith(String saved) async {
    final saves = jsonDecode(
      File('test/fixtures/settings_saved_by_6.9.2.json').readAsStringSync(),
    );
    final fastestFirst = ['Gold US', 'Gold NL', 'Gold DE', 'Gold sos'];
    final storage = FakeSecureStorage()
      ..values['app_settings_v2'] = jsonEncode(saves[saved])
      ..values[flowLineKey] = jsonEncode(flowlineWithGold(fastestFirst));
    final container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    final settings = container.read(settingsProvider.notifier);
    await pumpEventQueue();
    await settings.updateSettingsBasedOnFlowLine();
    settings.sortLists();
    return settings.getPattern().split(',');
  }

  const others = ['Gold sos', 'Silver FI', 'Silver SE', 'A', 'B'];

  test('countries the user never sorted come fastest first', () async {
    expect(await methodsWith('untouched'), [
      ...['Gold US', 'Gold NL', 'Gold DE'],
      ...others,
    ]);
  });

  test('countries the user sorted keep their places', () async {
    expect(await methodsWith('sorted by the user'), [
      ...['Gold US', 'Gold DE', 'Gold NL'],
      ...others,
    ]);
  });
}
