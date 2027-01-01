import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// How much data went through, as the VPN core counts it: one run of the core
// as JSON, or on Android a list with the runs that ended without the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.defyx.vpn');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answer(Object? Function() reply) => messenger.setMockMethodCallHandler(
    channel,
    (call) async => call.method == 'getDataUse' ? reply() : null,
  );
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('one run, with nothing known of our own part', () async {
    answer(
      () => '{"since":1767139200000,"appsDown":5,"appsUp":2,"ownDown":null}',
    );
    final run = (await VpnBridge().getDataUse()).single;
    expect(run.since, 1767139200000);
    expect(run.apps, 7);
    expect(run.ownDown, isNull);
    expect(run.until, isNull);
  });

  test('the running one alone, as it stands now', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'getLiveDataUse'
          ? '{"since":1,"appsDown":5,"appsUp":2,"ownDown":null}'
          : null,
    );
    final run = await VpnBridge().getLiveDataUse();
    expect((run?.appsDown, run?.appsUp), (5, 2));

    // The tunnel isn't up, or the platform doesn't know the question.
    answer(() => null);
    expect(await VpnBridge().getLiveDataUse(), isNull);
    messenger.setMockMethodCallHandler(channel, null);
    expect(await VpnBridge().getLiveDataUse(), isNull);
  });

  test('ended runs come with when they ended', () async {
    answer(
      () =>
          '[{"since":1,"appsDown":4,"appsUp":0,"ownDown":9,"until":60000},'
          '{"since":70000,"appsDown":0,"appsUp":0,"ownDown":null}]',
    );
    final runs = await VpnBridge().getDataUse();
    expect(runs.first.until, DateTime.fromMillisecondsSinceEpoch(60000));
    expect(runs.first.ownDown, 9);
    expect(runs.last.until, isNull);
    // Kept as they came.
    expect(DataUse.parse('[${_json(runs.first)}]').single.apps, 4);
  });

  test('a core or a platform that does not count gives none', () async {
    answer(() => '');
    expect(await VpnBridge().getDataUse(), isEmpty);
    answer(() => throw MissingPluginException());
    expect(await VpnBridge().getDataUse(), isEmpty);
    answer(() => throw PlatformException(code: 'METHOD_ERROR'));
    expect(await VpnBridge().getDataUse(), isEmpty);
  });

  test('what is no count is left out', () {
    expect(DataUse.parse('{oops'), isEmpty);
    expect(DataUse.parse('[1, {"appsDown": 3}]'), isEmpty);
    expect(DataUse.parse(null), isEmpty);
    // A count never goes below nothing.
    expect(DataUse.parse('{"since":1,"appsDown":-5}').single.apps, 0);
  });
}

String _json(DataUse run) {
  final json = run.toJson();
  return '{${json.entries.map((e) => '"${e.key}":${e.value}').join(',')}}';
}
