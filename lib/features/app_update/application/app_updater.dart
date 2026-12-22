import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';

/// Runs an update the best way this build allows: inside the app when its
/// store has an in-app flow (Google Play), otherwise by opening the page it
/// came from (App Store, TestFlight, Microsoft Store, GitHub).
class AppUpdater {
  AppUpdater({this.inApp, required this.openStorePage});

  final InAppUpdateGateway? inApp;
  final Future<void> Function() openStorePage;

  /// Starts the update. A [required] one installs at once; an optional one
  /// downloads in the background, see [UpdateStep.downloaded].
  Future<UpdateStep> start({required bool required}) async {
    final gateway = inApp;
    if (gateway != null) {
      final state = await gateway.check();
      if (state == InAppUpdateState.downloaded) return UpdateStep.downloaded;
      if (state == InAppUpdateState.available) {
        final step = required
            ? await gateway.installNow()
            : await gateway.download();
        if (step != UpdateStep.failed) return step;
      }
    }
    await openStorePage();
    return UpdateStep.openedStore;
  }

  /// Whether an update finished downloading earlier and waits for a restart.
  Future<bool> hasDownloadedUpdate() async =>
      await inApp?.check() == InAppUpdateState.downloaded;

  Future<void> installDownloaded() async => inApp?.installDownloaded();
}
