import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:flutter/foundation.dart';

/// Runs an update the best way this build allows: inside the app when it
/// can (Google Play's flow, or the app's own download for GitHub builds),
/// otherwise by opening the page it came from (App Store, TestFlight,
/// Microsoft Store, GitHub).
class AppUpdater {
  AppUpdater({this.inApp, required this.openStorePage});

  final InAppUpdateGateway? inApp;
  final Future<void> Function() openStorePage;

  static final ValueListenable<double?> _noProgress = ValueNotifier(null);

  /// The app's own download, from 0 to 1; null when none runs.
  ValueListenable<double?> get progress => inApp?.progress ?? _noProgress;

  /// What the user will download, in bytes, when the app knows it.
  Future<int?> downloadSize() async {
    final gateway = inApp;
    if (gateway == null) return null;
    if (await gateway.check() != InAppUpdateState.available) return null;
    return gateway.downloadSize();
  }

  /// Starts the update. A [required] one installs at once; an optional one
  /// downloads in the background, see [UpdateStep.downloaded].
  Future<UpdateStep> start({required bool required}) async {
    final gateway = inApp;
    if (gateway != null) {
      final step = await _startInApp(gateway, required: required);
      if (step != null && step != UpdateStep.failed) return step;
    }
    await openStorePage();
    return UpdateStep.openedStore;
  }

  Future<UpdateStep?> _startInApp(
    InAppUpdateGateway gateway, {
    required bool required,
  }) async {
    switch (await gateway.check()) {
      case InAppUpdateState.downloaded:
        return required ? gateway.installDownloaded() : UpdateStep.downloaded;
      case InAppUpdateState.available:
        return required ? gateway.installNow() : gateway.download();
      case InAppUpdateState.none:
        return null;
    }
  }

  /// Whether an update finished downloading earlier and waits for a restart.
  Future<bool> hasDownloadedUpdate() async =>
      await inApp?.check() == InAppUpdateState.downloaded;

  /// Installs the downloaded update; the store page opens if that fails.
  Future<UpdateStep> installDownloaded() async {
    final step = await inApp?.installDownloaded() ?? UpdateStep.failed;
    if (step != UpdateStep.failed) return step;
    await openStorePage();
    return UpdateStep.openedStore;
  }
}
