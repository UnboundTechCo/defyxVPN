import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';

/// Toasts for an optional update that downloads in the background.
class UpdateInstallToasts {
  const UpdateInstallToasts._();

  /// Downloads the update and, once it is ready, offers the restart that
  /// installs it. Stores without an in-app flow open their page instead.
  static Future<void> downloadThenOffer(
    AppLocalizations l10n,
    AppUpdater updater,
  ) async {
    final step = await updater.start(required: false);
    if (step == UpdateStep.downloaded) offerRestart(l10n, updater);
  }

  /// "Update downloaded" with a Restart action. Restarting ends the tunnel,
  /// so it waits for the user instead of restarting on its own.
  static void offerRestart(AppLocalizations l10n, AppUpdater updater) {
    ToastUtil.showToast(
      l10n.updateReadyToInstall,
      duration: ToastUtil.askFor,
      actions: [
        DefyxToastAction(
          label: l10n.updateRestart,
          onTap: updater.installDownloaded,
        ),
      ],
    );
  }
}
