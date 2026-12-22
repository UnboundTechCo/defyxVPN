import 'dart:io';

import 'package:defyx_vpn/features/app_update/data/sideload_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/data/update_file_downloader.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';
import 'package:defyx_vpn/features/app_update/domain/update_download.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:version/version.dart';

/// Writes a fixed file instead of downloading; "verified" means it exists.
class _FakeDownloader implements UpdateFileDownloader {
  bool succeeds = true;
  int fetches = 0;

  @override
  Future<bool> fetch(
    UpdateDownload download,
    File target, {
    void Function(double progress)? onProgress,
  }) async {
    fetches++;
    onProgress?.call(0.5);
    if (!succeeds) return false;
    await target.writeAsString('apk');
    return true;
  }

  @override
  Future<bool> isVerified(UpdateDownload download, File file) => file.exists();
}

class _FakeInstaller implements PackageInstaller {
  InstallResult result = InstallResult.started;
  final installed = <String>[];

  @override
  Future<InstallResult> install(String path) async {
    installed.add(path);
    return result;
  }
}

void main() {
  late Directory dir;
  late _FakeDownloader downloader;
  late _FakeInstaller installer;
  late List<String> events;
  Version installed = Version(6, 6, 1);

  final download = UpdateDownload(
    version: Version(6, 7, 0),
    urls: [Uri.parse('https://mirror.example/a.apk')],
    sha256: 'ab' * 32,
    size: 3,
  );

  SideloadUpdateGateway gateway({UpdateDownload? offered}) =>
      SideloadUpdateGateway(
        findDownload: () async => offered ?? download,
        installedVersion: () async => installed,
        updatesDirectory: () async => dir,
        fileExtension: 'apk',
        downloader: downloader,
        installer: installer,
        beforeInstall: () async => events.add('beforeInstall'),
      );

  String fileFor(String version) => '${dir.path}/defyx-$version.apk';

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sideload_gateway_test');
    downloader = _FakeDownloader();
    installer = _FakeInstaller();
    events = [];
    installed = Version(6, 6, 1);
  });

  tearDown(() => dir.delete(recursive: true));

  test('a newer release is available, with its size', () async {
    final updates = gateway();
    expect(await updates.check(), InAppUpdateState.available);
    expect(await updates.downloadSize(), 3);
  });

  test('the version already installed is no update; old files go', () async {
    installed = Version(6, 7, 0);
    await File(fileFor('6.6.1')).writeAsString('old');

    expect(await gateway().check(), InAppUpdateState.none);
    expect(await gateway().downloadSize(), isNull);
    expect(dir.listSync(), isEmpty);
  });

  test('a download keeps only its file and reports progress', () async {
    await File(fileFor('6.6.9')).writeAsString('stale');
    final updates = gateway();
    final progress = <double?>[];
    updates.progress.addListener(() => progress.add(updates.progress.value));

    expect(await updates.download(), UpdateStep.downloaded);
    expect(progress, [0, 0.5, null]);
    expect(dir.listSync().map((entry) => entry.path), [fileFor('6.7.0')]);
    expect(await updates.check(), InAppUpdateState.downloaded);
  });

  test('two taps share one download', () async {
    final updates = gateway();
    await Future.wait([updates.download(), updates.download()]);
    expect(downloader.fetches, 1);
  });

  test('a failed download fails', () async {
    downloader.succeeds = false;
    expect(await gateway().download(), UpdateStep.failed);
  });

  test('install now downloads, then installs after beforeInstall', () async {
    final updates = gateway();
    expect(await updates.installNow(), UpdateStep.installing);
    expect(events, ['beforeInstall']);
    expect(installer.installed, [fileFor('6.7.0')]);
  });

  test('installing needs a verified file', () async {
    expect(await gateway().installDownloaded(), UpdateStep.failed);
    expect(installer.installed, isEmpty);
    expect(events, isEmpty);
  });

  test('a refused or blocked install is declined; an error fails', () async {
    final updates = gateway();
    await updates.download();
    for (final (result, step) in [
      (InstallResult.needsPermission, UpdateStep.declined),
      (InstallResult.declined, UpdateStep.declined),
      (InstallResult.failed, UpdateStep.failed),
    ]) {
      installer.result = result;
      expect(await updates.installDownloaded(), step, reason: '$result');
    }
    // The file stays for the next try.
    expect(File(fileFor('6.7.0')).existsSync(), isTrue);
  });
}
