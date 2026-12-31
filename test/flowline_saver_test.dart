import 'dart:convert';

import 'package:defyx_vpn/core/security/app_integrity.dart';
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

    test('tips and notifications are there once it says so', () async {
      Iterable<String>? saved;
      await FlowlineSaver(
        storage,
        onSettingsSaved: () => saved = storage.values.keys.toList(),
      ).savePayload({
        'tips': ['t1'],
      });
      expect(saved, containsAll([apiTipsKey, apiNotificationsKey]));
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

    Future<Object?> savedBy(
      Map<String, bool>? forceUpdate,
      String field,
    ) async {
      await saver.savePayload({
        'version': {'appleStore': '2.0.0'},
        'forceUpdate': forceUpdate,
      });
      final saved = jsonDecode(storage.values[apiVersionParametersKey]!);
      return (saved as Map)[field];
    }

    test('copies are warned until the flowline turns it off', () async {
      Future<Object?> offBy(Map<String, bool>? forceUpdate) =>
          savedBy(forceUpdate, copyWarningOffField);

      expect(await offBy(null), isFalse);
      expect(await offBy({'2.0.0': false}), isFalse);
      expect(await offBy({'unofficial': true}), isFalse);
      expect(await offBy({'unofficial': false}), isTrue);
    });

    test('a copy is blocked only by the key it is signed with', () async {
      final theirs = 'AB' * 32, another = 'CD' * 32;
      Future<Object?> blockedBy(Map<String, bool>? forceUpdate) =>
          savedBy(forceUpdate, copyBlockedField);
      expect(await blockedBy({theirs: true}), isFalse); // Signer unknown.

      addTearDown(AppIntegrity.reset);
      await AppIntegrity.check(
        signers: () async => [List.filled(32, 'AB').join(':')],
      );
      expect(await blockedBy(null), isFalse);
      expect(await blockedBy({another: true, 'unofficial': false}), isFalse);
      expect(await blockedBy({theirs: false}), isFalse);
      expect(await blockedBy({another: true, theirs: true}), isTrue);
    });

    test('a blocked key forces no update on anyone', () async {
      final forced = await savedBy({'AB' * 32: true}, 'minForcedVersion');
      expect(forced, isNull);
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
