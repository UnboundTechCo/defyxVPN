import 'dart:async';

import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:flutter/foundation.dart';

/// A store in-app update flow whose answers the test sets, recording calls.
class FakeInAppUpdateGateway implements InAppUpdateGateway {
  FakeInAppUpdateGateway({
    this.state = InAppUpdateState.available,
    this.installNowStep = UpdateStep.installing,
    this.downloadStep = UpdateStep.downloaded,
    this.installDownloadedStep = UpdateStep.installing,
    this.size,
  });

  InAppUpdateState state;
  UpdateStep installNowStep;
  UpdateStep downloadStep;
  UpdateStep installDownloadedStep;
  int? size;

  /// When set, [download] shows 42% and waits for it, like the app's own
  /// download in progress.
  Completer<void>? holdDownload;

  @override
  final ValueNotifier<double?> progress = ValueNotifier(null);

  @override
  Future<int?> downloadSize() async => size;
  final calls = <String>[];

  @override
  Future<InAppUpdateState> check() async => state;

  @override
  Future<UpdateStep> installNow() async {
    if (holdDownload != null) await download();
    calls.add('installNow');
    return installNowStep;
  }

  @override
  Future<UpdateStep> download() async {
    calls.add('download');
    final hold = holdDownload;
    if (hold != null) {
      progress.value = 0.42;
      await hold.future;
      progress.value = null;
    }
    return downloadStep;
  }

  @override
  Future<UpdateStep> installDownloaded() async {
    calls.add('installDownloaded');
    return installDownloadedStep;
  }
}

/// An [AppUpdater] over [gateway] that records store-page opens in [calls].
AppUpdater fakeAppUpdater(
  FakeInAppUpdateGateway? gateway,
  List<String> calls,
) => AppUpdater(
  inApp: gateway,
  openStorePage: () async => calls.add('openStorePage'),
);
