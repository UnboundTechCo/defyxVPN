import 'package:defyx_vpn/features/app_update/domain/sideload_files.dart';
import 'package:defyx_vpn/features/app_update/domain/update_download.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:version/version.dart';

final _hash = 'ab' * 32;

Map<String, Object> _file({
  Object? urls,
  Object? sha256,
  Object? size = 1000,
}) => {
  'urls': urls ?? ['https://mirror.example/a.apk'],
  'sha256': sha256 ?? _hash,
  'size': ?size,
};

void main() {
  group('UpdateDownload.pick', () {
    test('reads the first offered key', () {
      final download = UpdateDownload.pick(
        {
          'version': '6.7.0',
          'files': {
            'android-armeabi-v7a': _file(),
            'android-universal': _file(),
          },
        },
        ['android-arm64-v8a', 'android-armeabi-v7a', 'android-universal'],
      );

      expect(download!.version, Version(6, 7, 0));
      expect(download.urls.single.host, 'mirror.example');
      expect(download.sha256, _hash);
      expect(download.size, 1000);
    });

    test('takes upper-case hashes and keeps only https mirrors', () {
      final download = UpdateDownload.pick(
        {
          'version': '6.7.0+400',
          'files': {
            'windows-x64-installer': _file(
              urls: [
                'http://plain.example/a.exe',
                'https://b.example/a.exe',
                7,
              ],
              sha256: _hash.toUpperCase(),
            ),
          },
        },
        ['windows-x64-installer'],
      );

      expect(download!.sha256, _hash);
      expect(download.urls.map((url) => url.host), ['b.example']);
    });

    test('skips entries it cannot trust', () {
      for (final bad in [
        _file(sha256: 'not-a-hash'),
        _file(size: 0),
        _file(size: '1000'),
        _file(urls: ['http://plain.example/a.apk']),
        _file(urls: 'https://a.example/a.apk'),
      ]) {
        expect(
          UpdateDownload.pick(
            {
              'version': '6.7.0',
              'files': {'linux-x64-appimage': bad},
            },
            ['linux-x64-appimage'],
          ),
          isNull,
          reason: '$bad',
        );
      }
    });

    test('needs a version and files', () {
      expect(UpdateDownload.pick(null, ['a']), isNull);
      expect(
        UpdateDownload.pick(
          {
            'files': {'a': _file()},
          },
          ['a'],
        ),
        isNull,
      );
      expect(UpdateDownload.pick({'version': '6.7.0'}, ['a']), isNull);
      expect(
        UpdateDownload.pick(
          {
            'version': '6.7.0',
            'files': {'b': _file()},
          },
          ['a'],
        ),
        isNull,
      );
    });
  });

  group('sideloadFileKeys', () {
    test('Android tries the device ABIs, then the universal APK', () {
      expect(
        sideloadFileKeys(
          SideloadInstall.androidApk,
          androidAbis: ['arm64-v8a', 'armeabi-v7a'],
        ),
        ['android-arm64-v8a', 'android-armeabi-v7a', 'android-universal'],
      );
    });

    test('desktop has one file each; other installs none', () {
      expect(sideloadFileKeys(SideloadInstall.windowsInstaller), [
        'windows-x64-installer',
      ]);
      expect(sideloadFileKeys(SideloadInstall.linuxAppImage), [
        'linux-x64-appimage',
      ]);
      expect(sideloadFileKeys(SideloadInstall.macosDmg), ['macos-arm64-dmg']);
      expect(sideloadFileExtension(SideloadInstall.macosDmg), 'dmg');
      expect(sideloadFileKeys(SideloadInstall.none), isEmpty);
    });
  });
}
