// A device that uses an imported config counts among its owner's devices,
// and the config goes once the owner's plan has no room for it.
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_device_report.dart';
import 'package:defyx_vpn/features/premium/application/imported_device_provider.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/flowline_rig.dart';

Map<String, dynamic> _gold(String label, String? url, {String plan = '1'}) =>
    flowlineMethod(label, {
      'kind': 'premium',
      'planId': plan,
      'country': label,
      'steps': [
        {'url': 'base64://c2VydmVycw=='},
        if (url != null) {'url': url},
      ],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FlowlineRig rig;
  late List<(String, String, int?)> asked;
  ImportedDeviceAnswer? answer;

  setUp(() async {
    asked = [];
    answer = const DeviceCounted(55);
    rig = await FlowlineRig.start(
      saved: [builtInMethod],
      overrides: [
        countImportedDeviceProvider.overrideWithValue(({
          required subscriptionId,
          required link,
          countedAs,
        }) async {
          asked.add((subscriptionId, link, countedAs));
          return answer;
        }),
      ],
    );
  });

  Future<void> import() => rig.service.importFile(
    flowlinePayload([
      _gold('Gold SOS', null),
      _gold('Gold DE', 'https://sub/de'),
      _gold('Gold NL', 'https://sub/nl'),
      _gold('Silver', 'https://sub/silver', plan: '2'),
      builtInMethod,
    ]),
  );

  // The core names the method in use in capitals.
  Future<ImportedDeviceAnswer?> connect(String method) => rig.container
      .read(importedDeviceReportProvider)
      .send(method.toUpperCase());

  test('only an imported method asks', () async {
    await import();
    expect(await connect('Built-in'), isNull);
    expect(await connect('Unknown'), isNull);
    expect(asked, isEmpty);
  });

  test('asks with the address in use, or another one of the plan', () async {
    await import();
    answer = null;
    await connect('Gold NL');
    await connect('Gold SOS');
    expect(asked, [
      ('1', 'https://sub/nl', null),
      ('1', 'https://sub/de', null),
    ]);
  });

  test('keeps its entry through updates, for this plan alone', () async {
    await import();
    await connect('Gold DE');
    await rig.fetch([builtInMethod]);
    await rig.restart();
    await connect('Gold NL');
    await connect('Silver');
    expect(asked.map((ask) => ask.$3), [null, 55, null]);
  });

  test('a file imported again starts anew', () async {
    await import();
    await connect('Gold DE');
    await import();
    await connect('Gold DE');
    expect(asked.map((ask) => ask.$3), [null, null]);
  });

  for (final refusal in [const DeviceLimitReached(), const DeviceRemoved()]) {
    test('$refusal: the plan goes, the others stay', () async {
      await import();
      answer = refusal;
      expect(await connect('Gold DE'), refusal);
      expect(rig.savedLabels, ['Silver', 'Built-in']);
    });
  }

  test('without an answer nothing changes', () async {
    await import();
    final before = rig.storage.values[flowLineKey];
    answer = null;
    expect(await connect('Gold DE'), isNull);
    expect(jsonDecode(rig.storage.values[flowLineKey]!), jsonDecode(before!));
  });

  test("the account's own methods never ask", () async {
    rig.signIn();
    await rig.fetch([_gold('Gold DE', 'https://sub/de'), builtInMethod]);
    await connect('Gold DE');
    expect(asked, isEmpty);
  });
}
