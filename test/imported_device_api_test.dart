// What the backend is asked, and how its answers are read, when this device
// uses a config from an imported file.
import 'package:defyx_vpn/features/premium/data/api/imported_device_api.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/scripted_server.dart';

void main() {
  late ScriptedServer server;

  setUp(() async {
    server = ScriptedServer();
    await server.start();
    addTearDown(server.close);
  });

  Future<ImportedDeviceAnswer?> register({int? countedAs, String? at}) =>
      ImportedDeviceApi(at ?? server.baseUrl).register(
        subscriptionId: '7',
        link: 'https://sub/x',
        device: {'device_id': 'phone', 'os': 'android'},
        countedAs: countedAs,
      );

  test('asks without a sign-in, with the entry it has', () async {
    server.answer = (_) => (200, {'login_device_id': 55});
    final first = await register();
    await register(countedAs: 55);

    expect(first, isA<DeviceCounted>().having((a) => a.id, 'id', 55));
    final [asked, askedAgain] = server.seen;
    expect(asked.path, '/subscription/imported-device');
    expect(asked.auth, isNull);
    expect(asked.body, {
      'subscription_id': '7',
      'link': 'https://sub/x',
      'device_id': 'phone',
      'os': 'android',
    });
    expect(askedAgain.body['login_device_id'], 55);
  });

  test('brings what the plan has now, if the backend says it', () async {
    final method = {'label': 'Gold DE', 'planId': '7', 'steps': <Object>[]};
    server.answer = (_) => (
      200,
      {
        'login_device_id': 55,
        'flowLine': [method, 'nonsense'],
      },
    );
    final answer = await register();
    expect(
      answer,
      isA<DeviceCounted>().having((a) => a.methods, 'methods', [method]),
    );

    for (final odd in [null, 'text', <String, Object>{}]) {
      server.answer = (_) => (200, {'login_device_id': 55, 'flowLine': odd});
      expect(
        await register(),
        isA<DeviceCounted>().having((a) => a.methods, 'methods', isEmpty),
      );
    }
  });

  test('a full plan and a removed device', () async {
    server.answer = (_) =>
        (403, {'code': 'DEVICE_LIMIT_REACHED', 'device_limit': 2});
    expect(await register(), isA<DeviceLimitReached>());
    server.answer = (_) => (410, {'code': 'DEVICE_REMOVED'});
    expect(await register(countedAs: 55), isA<DeviceRemoved>());
  });

  test('anything else is no answer', () async {
    // 404 is also an older backend, which has no such route.
    for (final status in [401, 403, 404, 429, 500]) {
      server.answer = (_) => (status, {'message': 'no'});
      expect(await register(), isNull, reason: '$status');
    }
    expect(await register(at: 'http://127.0.0.1:1/'), isNull);
  });
}
