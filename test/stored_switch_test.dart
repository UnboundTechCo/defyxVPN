// The switches kept on the device: their defaults, what was chosen before,
// and what can't wait for a change asks for.
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/settings/application/quality_checks_setting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  ProviderContainer started() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nobody has the quality checks who did not turn them on', () async {
    final container = started();
    expect(container.read(qualityChecksSettingProvider), isFalse);
    final setting = container.read(qualityChecksSettingProvider.notifier);
    expect(await setting.chosen(), isFalse);
  });

  test('a choice is kept, and is there for the first who asks', () async {
    await started()
        .read(qualityChecksSettingProvider.notifier)
        .setEnabled(true);
    final setting = started().read(qualityChecksSettingProvider.notifier);
    expect(await setting.chosen(), isTrue);
  });

  test('a change while the stored choice is being read counts', () async {
    SharedPreferences.setMockInitialValues({'quality_checks_enabled': true});
    final container = started();
    final setting = container.read(qualityChecksSettingProvider.notifier);
    await setting.setEnabled(false);
    expect(await setting.chosen(), isFalse);
    expect(container.read(qualityChecksSettingProvider), isFalse);
  });

  test('the feedback question keeps its key and its default', () async {
    expect(
      await started().read(configFeedbackSettingProvider.notifier).chosen(),
      isTrue,
    );
    SharedPreferences.setMockInitialValues({'config_feedback_enabled': false});
    expect(
      await started().read(configFeedbackSettingProvider.notifier).chosen(),
      isFalse,
    );
  });
}
