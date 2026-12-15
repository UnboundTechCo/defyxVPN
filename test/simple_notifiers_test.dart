import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/logs/application/logs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The small notifiers: initial state, what they store, and the providers
// that main overrides.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> containerWith(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final p = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        hapticsProvider.overrideWith(() => HapticsNotifier(p)),
        languageProvider.overrideWith(() => LanguageNotifier(p)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('haptics default to on and remember being turned off', () async {
    final container = await containerWith({});
    expect(container.read(hapticsProvider), isTrue);
    await container.read(hapticsProvider.notifier).setEnabled(false);
    expect(container.read(hapticsProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('haptics_enabled'), isFalse);
  });

  test('haptics start from the stored value', () async {
    final container = await containerWith({'haptics_enabled': false});
    expect(container.read(hapticsProvider), isFalse);
  });

  test('a chosen language is read back without auto-detect', () async {
    final container = await containerWith({
      'language_auto_detect': false,
      'selected_language': 'fa',
    });
    final state = container.read(languageProvider);
    expect(state.language, AppLanguage.persian);
    expect(state.isAutoDetect, isFalse);
    expect(
      container.read(languageProvider.notifier).currentLocale.languageCode,
      'fa',
    );
  });

  test('changing the language stores it and turns auto-detect off', () async {
    final container = await containerWith({});
    expect(container.read(languageProvider).isAutoDetect, isTrue);
    final seen = <LanguageState>[];
    container.listen(languageProvider, (_, next) => seen.add(next));

    await container
        .read(languageProvider.notifier)
        .changeLanguage(AppLanguage.russian);

    expect(seen.first.isLoading, isTrue);
    expect(container.read(languageProvider).language, AppLanguage.russian);
    expect(container.read(languageProvider).isLoading, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('language_auto_detect'), isFalse);
    expect(prefs.getString('selected_language'), 'ru');

    await container.read(languageProvider.notifier).enableAutoDetect();
    expect(container.read(languageProvider).isAutoDetect, isTrue);
    expect(prefs.getBool('language_auto_detect'), isTrue);
  });

  test('haptics and language must be overridden', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(() => container.read(hapticsProvider), throwsA(anything));
    expect(() => container.read(languageProvider), throwsA(anything));
  });

  test('the group name is stored in upper case and can be cleared', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(groupStateProvider.notifier).setGroupName('gold');
    expect(container.read(groupStateProvider).groupName, 'GOLD');
    container.read(groupStateProvider.notifier).clearGroupName();
    expect(container.read(groupStateProvider).groupName, '');
  });

  test('the logger status starts at loading and follows each call', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(loggerStateProvider.notifier);
    expect(container.read(loggerStateProvider).status, LoggerStatus.loading);
    notifier.setConnecting();
    expect(container.read(loggerStateProvider).status, LoggerStatus.connecting);
    notifier.setSwitchingMethod();
    expect(
      container.read(loggerStateProvider).status,
      LoggerStatus.switchingMethod,
    );
    notifier.setLoading();
    expect(container.read(loggerStateProvider).status, LoggerStatus.loading);
  });
}
