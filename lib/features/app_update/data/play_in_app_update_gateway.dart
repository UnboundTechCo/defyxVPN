import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// Google Play In-App Updates. Works only in a build installed from Play;
/// anywhere else [check] answers [InAppUpdateState.none].
class PlayInAppUpdateGateway implements InAppUpdateGateway {
  AppUpdateInfo? _info;

  @override
  final ValueListenable<double?> progress = ValueNotifier(null);

  /// Play's own screen shows the size.
  @override
  Future<int?> downloadSize() async => null;

  @override
  Future<InAppUpdateState> check() async {
    try {
      final info = _info = await InAppUpdate.checkForUpdate();
      if (info.installStatus == InstallStatus.downloaded) {
        return InAppUpdateState.downloaded;
      }
      return info.updateAvailability == UpdateAvailability.updateAvailable
          ? InAppUpdateState.available
          : InAppUpdateState.none;
    } catch (e) {
      AppLog.warning('Play in-app update check failed: $e');
      return InAppUpdateState.none;
    }
  }

  @override
  Future<UpdateStep> installNow() => _run(
    allowed: _info?.immediateUpdateAllowed ?? false,
    start: InAppUpdate.performImmediateUpdate,
    onSuccess: UpdateStep.installing,
  );

  @override
  Future<UpdateStep> download() => _run(
    allowed: _info?.flexibleUpdateAllowed ?? false,
    start: InAppUpdate.startFlexibleUpdate,
    onSuccess: UpdateStep.downloaded,
  );

  @override
  Future<UpdateStep> installDownloaded() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
      return UpdateStep.installing;
    } catch (e) {
      AppLog.warning('Play in-app update install failed: $e');
      return UpdateStep.failed;
    }
  }

  Future<UpdateStep> _run({
    required bool allowed,
    required Future<AppUpdateResult> Function() start,
    required UpdateStep onSuccess,
  }) async {
    if (!allowed) return UpdateStep.failed;
    try {
      return switch (await start()) {
        AppUpdateResult.success => onSuccess,
        AppUpdateResult.userDeniedUpdate => UpdateStep.declined,
        AppUpdateResult.inAppUpdateFailed => UpdateStep.failed,
      };
    } catch (e) {
      AppLog.warning('Play in-app update failed: $e');
      return UpdateStep.failed;
    }
  }
}
