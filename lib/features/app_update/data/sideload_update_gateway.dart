import 'dart:io';

import 'package:defyx_vpn/features/app_update/data/update_file_downloader.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';
import 'package:defyx_vpn/features/app_update/domain/update_download.dart';
import 'package:flutter/foundation.dart';
import 'package:version/version.dart';

/// The app's own update flow for builds from outside a store (the GitHub
/// APK, the Windows installer, the AppImage): it downloads the file FlowLine
/// names, checks its SHA-256 and hands it to the platform's installer.
class SideloadUpdateGateway implements InAppUpdateGateway {
  SideloadUpdateGateway({
    required this.findDownload,
    required this.installedVersion,
    required this.updatesDirectory,
    required this.fileExtension,
    required this.downloader,
    required this.installer,
    this.beforeInstall,
  });

  /// The file for this device from the saved FlowLine, if any.
  final Future<UpdateDownload?> Function() findDownload;
  final Future<Version?> Function() installedVersion;

  /// Where update files are kept; emptied of everything else.
  final Future<Directory> Function() updatesDirectory;
  final String fileExtension;
  final UpdateFileDownloader downloader;
  final PackageInstaller installer;

  /// Runs right before the installer (on desktop: disconnect the VPN, so
  /// the system proxy isn't left pointing at a tunnel that is gone).
  final Future<void> Function()? beforeInstall;

  final ValueNotifier<double?> _progress = ValueNotifier(null);
  Future<UpdateStep>? _running;
  String? _verifiedPath;

  @override
  ValueListenable<double?> get progress => _progress;

  @override
  Future<InAppUpdateState> check() async {
    final current = await _current();
    if (current == null) {
      await _keepOnly(null);
      return InAppUpdateState.none;
    }
    final (download, file) = current;
    return await _isVerified(download, file)
        ? InAppUpdateState.downloaded
        : InAppUpdateState.available;
  }

  @override
  Future<int?> downloadSize() async => (await _current())?.$1.size;

  @override
  Future<UpdateStep> download() =>
      _running ??= _download().whenComplete(() => _running = null);

  @override
  Future<UpdateStep> installNow() async {
    final step = await download();
    return step == UpdateStep.downloaded ? installDownloaded() : step;
  }

  @override
  Future<UpdateStep> installDownloaded() async {
    final current = await _current();
    if (current == null || !await _isVerified(current.$1, current.$2)) {
      return UpdateStep.failed;
    }
    await beforeInstall?.call();
    return switch (await installer.install(current.$2.path)) {
      InstallResult.started => UpdateStep.installing,
      InstallResult.needsPermission ||
      InstallResult.declined => UpdateStep.declined,
      InstallResult.failed => UpdateStep.failed,
    };
  }

  Future<UpdateStep> _download() async {
    final current = await _current();
    if (current == null) return UpdateStep.failed;
    final (download, file) = current;
    _progress.value = 0;
    try {
      final ok = await downloader.fetch(
        download,
        file,
        onProgress: (value) => _progress.value = value,
      );
      if (!ok) return UpdateStep.failed;
      _verifiedPath = file.path;
      await _keepOnly(file);
      return UpdateStep.downloaded;
    } finally {
      _progress.value = null;
    }
  }

  /// The newer release's file and where it is saved; null when there is
  /// none or this copy is already that version.
  Future<(UpdateDownload, File)?> _current() async {
    final download = await findDownload();
    final installed = await installedVersion();
    if (download == null || installed == null) return null;
    if (download.version <= installed) return null;
    final dir = await updatesDirectory();
    final name = 'defyx-${download.version}.$fileExtension';
    return (download, File('${dir.path}${Platform.pathSeparator}$name'));
  }

  Future<bool> _isVerified(UpdateDownload download, File file) async {
    if (_verifiedPath == file.path && await file.exists()) return true;
    final verified = await downloader.isVerified(download, file);
    if (verified) _verifiedPath = file.path;
    return verified;
  }

  /// Deletes old update files: everything but [keep] and its partial
  /// download.
  Future<void> _keepOnly(File? keep) async {
    final dir = await updatesDirectory();
    if (!await dir.exists()) return;
    await for (final entry in dir.list()) {
      if (keep != null &&
          (entry.path == keep.path || entry.path == '${keep.path}.part')) {
        continue;
      }
      try {
        await entry.delete(recursive: true);
      } on FileSystemException {
        // In use or gone; the next check tries again.
      }
    }
  }
}
