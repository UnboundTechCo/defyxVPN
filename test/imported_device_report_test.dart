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
  // What a plan's own answer is, where it differs.
  late Map<String, ImportedDeviceAnswer?> answerFor;

  setUp(() async {
    asked = [];
    answer = const DeviceCounted(55);
    answerFor = {};
    rig = await FlowlineRig.start(
      saved: [builtInMethod],
      overrides: [
        countImportedDeviceProvider.overrideWithValue(({
          required subscriptionId,
          required link,
          countedAs,
        }) async {
          asked.add((subscriptionId, link, countedAs));
          return answerFor.containsKey(subscriptionId)
              ? answerFor[subscriptionId]
              : answer;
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
  Future<List<ImportedDeviceAnswer>> connect(String method) => rig.container
      .read(importedDeviceReportProvider)
      .send(method.toUpperCase());

  test('a file that was never used asks nothing', () async {
    await import();
    expect(await connect('Built-in'), isEmpty);
    expect(await connect('Unknown'), isEmpty);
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
    expect(asked, [
      ('1', 'https://sub/de', null),
      ('1', 'https://sub/nl', 55),
      ('2', 'https://sub/silver', null),
      // Plan 1 counts the device, so it is asked about whatever is in use.
      ('1', 'https://sub/de', 55),
    ]);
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
      expect(await connect('Gold DE'), [refusal]);
      expect(rig.savedLabels, ['Silver', 'Built-in']);
    });
  }

  test('without an answer nothing changes', () async {
    await import();
    final before = rig.storage.values[flowLineKey];
    answer = null;
    expect(await connect('Gold DE'), isEmpty);
    expect(jsonDecode(rig.storage.values[flowLineKey]!), jsonDecode(before!));
  });

  group('what the plan has now', () {
    // Germany moved to another server, the Netherlands are gone.
    final now = [
      _gold('Gold FR', 'https://sub/fr'),
      _gold('Gold DE', 'https://sub/de-new'),
    ];

    test('takes the place of what the file had', () async {
      await import();
      answer = DeviceCounted(55, methods: now);
      await connect('Gold NL');
      expect(rig.savedLabels, ['Gold FR', 'Gold DE', 'Silver', 'Built-in']);

      // It is imported still: it stays, and asks with its new address.
      await rig.fetch([builtInMethod]);
      await rig.restart();
      asked.clear();
      await connect('Gold DE');
      expect(rig.savedLabels, ['Gold FR', 'Gold DE', 'Silver', 'Built-in']);
      expect(asked, [('1', 'https://sub/de-new', 55)]);
    });

    test('comes through a built-in method when its servers are gone', () async {
      await import();
      await connect('Gold DE');
      answer = DeviceCounted(55, methods: now);
      await connect('Built-in');
      expect(rig.savedLabels, ['Gold FR', 'Gold DE', 'Silver', 'Built-in']);
    });

    test('keeps names apart, and leaves the other plan alone', () async {
      await import();
      answer = DeviceCounted(
        55,
        methods: [
          _gold('Silver', 'https://sub/1'),
          _gold('Silver', 'https://sub/other', plan: '2'),
        ],
      );
      await connect('Gold DE');
      expect(rig.savedLabels, ['Silver 2', 'Silver', 'Built-in']);
    });

    test('does not bring back what the user removed meanwhile', () async {
      await import();
      await connect('Gold DE');
      await rig.service.removeImported();
      await rig.service.countedAs('1', 55, current: now);
      expect(rig.savedLabels, ['Built-in']);
    });

    test('a refusal for one plan leaves the others', () async {
      await import();
      await connect('Silver');
      answerFor = {
        '1': const DeviceRemoved(),
        '2': DeviceCounted(
          56,
          methods: [_gold('Silver', 'https://sub/new', plan: '2')],
        ),
      };
      expect(await connect('Gold DE'), hasLength(2));
      expect(rig.savedLabels, ['Silver', 'Built-in']);
    });
  });

  test("the account's own methods never ask", () async {
    rig.signIn();
    await rig.fetch([_gold('Gold DE', 'https://sub/de'), builtInMethod]);
    await connect('Gold DE');
    expect(asked, isEmpty);
  });
}
