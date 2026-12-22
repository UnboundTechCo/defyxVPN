import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';

/// A store in-app update flow whose answers the test sets, recording calls.
class FakeInAppUpdateGateway implements InAppUpdateGateway {
  FakeInAppUpdateGateway({
    this.state = InAppUpdateState.available,
    this.installNowStep = UpdateStep.installing,
    this.downloadStep = UpdateStep.downloaded,
  });

  InAppUpdateState state;
  UpdateStep installNowStep;
  UpdateStep downloadStep;
  final calls = <String>[];

  @override
  Future<InAppUpdateState> check() async => state;

  @override
  Future<UpdateStep> installNow() async {
    calls.add('installNow');
    return installNowStep;
  }

  @override
  Future<UpdateStep> download() async {
    calls.add('download');
    return downloadStep;
  }

  @override
  Future<void> installDownloaded() async => calls.add('installDownloaded');
}

/// An [AppUpdater] over [gateway] that records store-page opens in [calls].
AppUpdater fakeAppUpdater(
  FakeInAppUpdateGateway? gateway,
  List<String> calls,
) => AppUpdater(
  inApp: gateway,
  openStorePage: () async => calls.add('openStorePage'),
);
