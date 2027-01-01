import 'dart:io';

import 'package:defyx_vpn/features/vpn/domain/original_app_source.dart';
import 'package:flutter_test/flutter_test.dart';

const _download =
    'https://github.com/UnboundTechCo/defyxVPN/releases/latest/download/';

String _apkFor(List<String> abis) {
  final url = OriginalAppSource.github.url(abis);
  expect(url, startsWith(_download));
  return url.substring(_download.length);
}

void main() {
  test('GitHub gives the APK made for the device', () {
    expect(
      _apkFor(['arm64-v8a', 'armeabi-v7a', 'armeabi']),
      'DefyxVPN-Android-arm64-v8a.apk',
    );
    expect(
      _apkFor(['armeabi-v7a', 'armeabi']),
      'DefyxVPN-Android-armeabi-v7a.apk',
    );
    expect(_apkFor(['x86_64', 'arm64-v8a']), 'DefyxVPN-Android-x86_64.apk');
  });

  test('and the universal one to any other', () {
    expect(_apkFor(['riscv64']), 'DefyxVPN-Android-universal.apk');
    expect(_apkFor(const []), 'DefyxVPN-Android-universal.apk');
  });

  test('the macOS DMG is a required self-update file', () {
    final released = File(
      '.github/scripts/stores/self_update_files.mjs',
    ).readAsStringSync();
    expect(released, contains("'DefyxVPN-macOS.dmg'"));
  });

  // The name of a file a release doesn't have would answer 404.
  test('every APK is one a release must have', () {
    final released = File(
      '.github/scripts/stores/self_update_files.mjs',
    ).readAsStringSync();
    for (final abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64', 'none']) {
      expect(released, contains("'${_apkFor([abi])}'"));
    }
  });

  test('Google Play opens our page', () {
    expect(
      OriginalAppSource.googlePlay.url(const []),
      'https://play.google.com/store/apps/details?id=de.unboundtech.defyxvpn',
    );
  });
}
