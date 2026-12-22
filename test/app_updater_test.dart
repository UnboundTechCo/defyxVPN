import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_in_app_update_gateway.dart';

void main() {
  late List<String> storeOpens;

  setUp(() => storeOpens = []);

  test('a build without an in-app flow opens its store page', () async {
    final updater = fakeAppUpdater(null, storeOpens);
    expect(await updater.start(required: true), UpdateStep.openedStore);
    expect(storeOpens, ['openStorePage']);
    expect(await updater.hasDownloadedUpdate(), isFalse);
  });

  test('a required update installs at once in the app', () async {
    final gateway = FakeInAppUpdateGateway();
    final updater = fakeAppUpdater(gateway, storeOpens);
    expect(await updater.start(required: true), UpdateStep.installing);
    expect(gateway.calls, ['installNow']);
    expect(storeOpens, isEmpty);
  });

  test('an optional update downloads in the background', () async {
    final gateway = FakeInAppUpdateGateway();
    final updater = fakeAppUpdater(gateway, storeOpens);
    expect(await updater.start(required: false), UpdateStep.downloaded);
    expect(gateway.calls, ['download']);
    expect(storeOpens, isEmpty);
  });

  test('a failed in-app update falls back to the store page', () async {
    final gateway = FakeInAppUpdateGateway(
      installNowStep: UpdateStep.failed,
      downloadStep: UpdateStep.failed,
    );
    final updater = fakeAppUpdater(gateway, storeOpens);
    expect(await updater.start(required: true), UpdateStep.openedStore);
    expect(await updater.start(required: false), UpdateStep.openedStore);
    expect(storeOpens, ['openStorePage', 'openStorePage']);
  });

  test('a declined update does not open the store page', () async {
    final gateway = FakeInAppUpdateGateway(installNowStep: UpdateStep.declined);
    final updater = fakeAppUpdater(gateway, storeOpens);
    expect(await updater.start(required: true), UpdateStep.declined);
    expect(storeOpens, isEmpty);
  });

  test('the store having no in-app update opens the store page', () async {
    final gateway = FakeInAppUpdateGateway(state: InAppUpdateState.none);
    final updater = fakeAppUpdater(gateway, storeOpens);
    expect(await updater.start(required: false), UpdateStep.openedStore);
    expect(gateway.calls, isEmpty);
  });

  test('an already downloaded update is not downloaded again', () async {
    final gateway = FakeInAppUpdateGateway(state: InAppUpdateState.downloaded);
    final updater = fakeAppUpdater(gateway, storeOpens);
    expect(await updater.hasDownloadedUpdate(), isTrue);
    expect(await updater.start(required: false), UpdateStep.downloaded);
    await updater.installDownloaded();
    expect(gateway.calls, ['installDownloaded']);
  });
}
