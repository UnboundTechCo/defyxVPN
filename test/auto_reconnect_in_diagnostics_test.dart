// Auto Reconnect is toggled from Settings › Diagnostics & Experiments, not
// from the Escape Mode list, while it stays saved with the traffic group.
import 'dart:convert';

import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/settings_groups_list.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';

void main() {
  late FakeSecureStorage storage;
  late ProviderContainer container;

  setUp(() {
    storage = FakeSecureStorage();
    storage.values[flowLineKey] = jsonEncode([
      {'label': 'A', 'enabled': true},
    ]);
  });

  Future<void> pump(WidgetTester tester, Widget body) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
        languageProvider.overrideWith(() => LanguageNotifier(prefs)),
      ],
    );
    addTearDown(container.dispose);
    container.read(settingsProvider.notifier);
    await tester.runAsync(() async {
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (context, child) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SingleChildScrollView(child: body)),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder autoReconnectSwitch() => find.byWidgetPredicate(
    (w) => w is LabeledSwitch && w.label == 'Auto Reconnect',
  );

  testWidgets('the settings list no longer shows Auto Reconnect', (
    tester,
  ) async {
    await pump(tester, const SettingsGroupsList());
    expect(
      find.textContaining(RegExp('kill switch', caseSensitive: false)),
      findsWidgets,
    );
    expect(
      find.textContaining(RegExp('auto reconnect', caseSensitive: false)),
      findsNothing,
    );
  });

  testWidgets('the diagnostics dialog toggles Auto Reconnect', (tester) async {
    await pump(tester, const DiagnosticsExperimentsDialog());
    final notifier = container.read(settingsProvider.notifier);

    expect(autoReconnectSwitch(), findsOneWidget);
    expect(notifier.isHealthCheckEnabled(), isTrue);
    expect(tester.widget<LabeledSwitch>(autoReconnectSwitch()).value, isTrue);

    tester.widget<LabeledSwitch>(autoReconnectSwitch()).onChanged(false);
    await tester.pump();

    expect(notifier.isHealthCheckEnabled(), isFalse);
    expect(tester.widget<LabeledSwitch>(autoReconnectSwitch()).value, isFalse);
    // Let the save scheduled by the switch run.
    await tester.pump(const Duration(seconds: 5));
  });
}
