// The app shows only the tips it loaded: without any there are none, no
// story waits, and the first ones show without a restart.

import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/app_build.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_saver.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);

  late FakeSecureStorage storage;
  late ProviderContainer app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'selected_language': 'fa',
      'language_auto_detect': false,
    });
    final prefs = await SharedPreferences.getInstance();
    storage = FakeSecureStorage();
    app = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        languageProvider.overrideWith(() => LanguageNotifier(prefs)),
        appBuildProvider.overrideWith((ref) async => 400),
      ],
    );
    addTearDown(app.dispose);
    // As the info button does, for as long as the app runs.
    app.listen(hasUnseenStoryProvider, (_, _) {});
  });

  Future<List<String>> tips() async => [
    for (final hint in await app.read(selectedHintsProvider.future))
      hint.message,
  ];

  Future<bool> storyWaits() async {
    await app.read(storiesProvider.future);
    return app.read(hasUnseenStoryProvider);
  }

  for (final (name, saved) in [
    ('nothing loaded yet', null),
    ('an empty list', '[]'),
    ('none for this phone', '[{"desc":"A","audience":{"platforms":["tv"]}}]'),
    ('only one that ended', '[{"desc":"A","until":"2020-01-01T00:00:00Z"}]'),
    ('a broken list', '[{"title":"no text"}'),
  ]) {
    test('$name: no tips, and no story waits', () async {
      if (saved != null) storage.values[apiTipsKey] = saved;
      expect(await tips(), isEmpty);
      expect(await storyWaits(), isFalse);
    });
  }

  test('on a first start the tips show once they are loaded', () async {
    expect(await tips(), isEmpty);

    final saver = FlowlineSaver(
      storage,
      onSettingsSaved: () =>
          app.read(flowlineSettingsRevisionProvider.notifier).state++,
    );
    await saver.savePayload({
      'tips': [
        {
          'desc': 'Leave a site out',
          'translate': {
            'fa': {'desc': 'یه سایت رو بیرون بذار'},
          },
        },
      ],
    });
    expect(await tips(), ['یه سایت رو بیرون بذار']);
    expect(await storyWaits(), isTrue);
  });
}
