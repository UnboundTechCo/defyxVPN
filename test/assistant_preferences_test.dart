import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/features/support/domain/assistant_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AssistantPreferences> loaded(ProviderContainer container) async {
    container.read(assistantPreferencesProvider);
    await Future<void>.delayed(Duration.zero);
    return container.read(assistantPreferencesProvider);
  }

  test('both are on until the user turns them off', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await loaded(container), const AssistantPreferences());
  });

  test('what the user turned off stays off on the next run', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    await loaded(first);
    await first
        .read(assistantPreferencesProvider.notifier)
        .setShareDetails(false);
    await first.read(assistantPreferencesProvider.notifier).setTraining(false);
    first.dispose();

    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(
      await loaded(next),
      const AssistantPreferences(shareDetails: false, training: false),
    );
  });
}
