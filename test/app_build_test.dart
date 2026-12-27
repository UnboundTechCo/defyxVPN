// The build number stories are targeted by: Android's own channel (its
// version code can differ), package info elsewhere, null when unreadable.

import 'package:defyx_vpn/core/platform/app_build.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void _packageBuild(String buildNumber) => PackageInfo.setMockInitialValues(
  appName: 'Defyx',
  packageName: 'x',
  version: '6.9.2',
  buildNumber: buildNumber,
  buildSignature: '',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('com.defyx.app_build');

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Android answers itself, not its version code', () async {
    _packageBuild('1000385');
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'number' ? 385 : null,
    );
    expect(await readAppBuild(isAndroid: true), 385);
  });

  test('other platforms read the package info', () async {
    _packageBuild('385');
    expect(await readAppBuild(isAndroid: false), 385);
    _packageBuild('');
    expect(await readAppBuild(isAndroid: false), isNull);
  });

  test('null when Android gives no answer', () async {
    expect(await readAppBuild(isAndroid: true), isNull);
  });
}
