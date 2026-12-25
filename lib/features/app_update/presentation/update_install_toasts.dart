import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:toastification/toastification.dart';

/// Toasts for an optional update that downloads in the background.
class UpdateInstallToasts {
  const UpdateInstallToasts._();

  /// toastification's exit animation. A toast shown before it ends waits
  /// for the one going away, so the offer follows only after it.
  static const _toastExit = Duration(milliseconds: 600);

  /// Downloads the update and, once it is ready, offers the restart that
  /// installs it. Stores without an in-app flow open their page instead.
  /// [onNotInstalled] runs when a tapped Restart didn't install (Android
  /// first asks to allow installs), so the offer can come back.
  static Future<void> downloadThenOffer(
    AppLocalizations l10n,
    AppUpdater updater, {
    required void Function() onNotInstalled,
  }) async {
    ToastificationItem? downloading;
    // Play shows its own screen; only the app's own download is told.
    void tellDownloading() {
      if (downloading != null || updater.progress.value == null) return;
      downloading = ToastUtil.showToast(l10n.updateDownloading);
    }

    updater.progress.addListener(tellDownloading);
    try {
      final step = await updater.start(required: false);
      // Done downloading: its toast goes before the next one comes.
      final told = downloading;
      if (told != null) {
        toastification.dismiss(told);
        await Future<void>.delayed(_toastExit);
      }
      if (step == UpdateStep.downloaded) {
        offerRestart(l10n, updater, onNotInstalled: onNotInstalled);
      }
    } finally {
      updater.progress.removeListener(tellDownloading);
    }
  }

  /// "Update downloaded" with a Restart action. Restarting ends the tunnel,
  /// so it waits for the user instead of restarting on its own.
  static void offerRestart(
    AppLocalizations l10n,
    AppUpdater updater, {
    required void Function() onNotInstalled,
  }) {
    ToastUtil.showToast(
      l10n.updateReadyToInstall,
      duration: ToastUtil.askFor,
      actions: [
        DefyxToastAction(
          label: l10n.updateRestart,
          onTap: () async {
            final step = await updater.installDownloaded();
            if (step == UpdateStep.declined) onNotInstalled();
          },
        ),
      ],
    );
  }
}
