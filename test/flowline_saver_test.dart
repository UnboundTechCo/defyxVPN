import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_saver.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';

class _UnreadableStorage extends FakeSecureStorage {
  @override
  Future<String?> read(String key) async => throw StateError('locked');
}

void main() {
  group('FlowlineSaver', () {
    late FakeSecureStorage storage;
    late int settingsSaved;
    late FlowlineSaver saver;

    setUp(() {
      storage = FakeSecureStorage();
      settingsSaved = 0;
      saver = FlowlineSaver(storage, onSettingsSaved: () => settingsSaved++);
    });

    test('stores each part of the payload under its key', () async {
      await saver.savePayload({
        'advertise': {'on': true},
        'settings': {'disabledAdmob': <String>[]},
        'tips': ['t1'],
        // This build is an App Store one: its entries are under appleStore.
        'version': {'appleStore': '2.0.0', 'github': '3.0.0'},
        'forceUpdate': {'2.0.0': true},
        'recommendedVersion': {'appleStore': '1.9.0'},
        'changeLog': {
          '2.0.0': ['fix'],
        },
      });

      expect(jsonDecode(storage.values[apiAvertiseKey]!), {
        'api_advertise': {'on': true},
      });
      expect(jsonDecode(storage.values[flowlineSettingsKey]!), {
        'disabledAdmob': <String>[],
      });
      expect(jsonDecode(storage.values[apiTipsKey]!), ['t1']);
      final version = jsonDecode(storage.values[apiVersionParametersKey]!);
      expect(version['api_app_version'], '2.0.0');
      expect(version['minForcedVersion'], '2.0.0');
      expect(version['recommendedVersion'], '1.9.0');
      expect(version['changeLog'], ['fix']);
      expect(settingsSaved, 1);
    });

    test('keeps only this store\'s update files', () async {
      Map<String, Object> filesOf(String version) => {
        'version': version,
        'files': {'windows-x64-installer': <String, Object>{}},
      };
      await saver.savePayload({
        'version': {'appleStore': '2.0.0', 'github': '6.7.0'},
        'downloads': {
          'github': filesOf('6.7.0'),
          'appleStore': filesOf('2.0.0'),
        },
      });
      // This build is an App Store one: its entry is under appleStore.
      final version = jsonDecode(storage.values[apiVersionParametersKey]!);
      expect(version['downloads'], filesOf('2.0.0'));

      await saver.savePayload({
        'version': {'appleStore': '2.0.0'},
      });
      final without = jsonDecode(storage.values[apiVersionParametersKey]!);
      expect(without['downloads'], isNull);
    });

    test('copies may connect only while the flowline says so', () async {
      Future<Object?> allowedBy(Map<String, bool> forceUpdate) async {
        await saver.savePayload({'forceUpdate': forceUpdate});
        final saved = jsonDecode(storage.values[apiVersionParametersKey]!);
        return (saved as Map)[copiesAllowedField];
      }

      expect(await allowedBy({'2.0.0': false}), isFalse);
      expect(await allowedBy({'unofficial': true}), isFalse);
      expect(await allowedBy({'unofficial': false}), isTrue);
    });

    test('a payload without settings or tips saves empty settings', () async {
      await saver.savePayload({});
      expect(jsonDecode(storage.values[flowlineSettingsKey]!), isEmpty);
      expect(storage.values.containsKey(apiTipsKey), isFalse);
      expect(settingsSaved, 1);
    });

    test('saveMethods stores the methods as JSON', () async {
      await saver.saveMethods([
        {'label': 'A'},
      ]);
      expect(jsonDecode(storage.values[flowLineKey]!), [
        {'label': 'A'},
      ]);
    });
  });

  group('readSavedFlowlineSettings', () {
    test('null when nothing is saved', () async {
      expect(await readSavedFlowlineSettings(FakeSecureStorage()), isNull);
    });

    test('null when the storage cannot be read', () async {
      expect(await readSavedFlowlineSettings(_UnreadableStorage()), isNull);
    });

    test('parses saved settings', () async {
      final storage = FakeSecureStorage();
      storage.values[flowlineSettingsKey] = jsonEncode({
        'disabledAdmob': ['IR'],
        'backendUrls': ['https://a.example'],
      });
      final settings = await readSavedFlowlineSettings(storage);
      expect(settings!.disabledAdmob, ['ir']);
      expect(settings.baseUrls, ['https://a.example']);
    });
  });
}
