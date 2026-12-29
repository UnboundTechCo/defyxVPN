// Under the status after a failed connect: that the network is the cause, as
// the core's message says, or what the user can change to get through.
import 'package:defyx_vpn/features/home/application/failed_connect_note.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/failed_connect_text.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_network_status.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/method_sections_fixtures.dart';

const _flowline = [
  {'label': 'Gold', 'kind': 'premium', 'isPremium': true, 'enabled': true},
  {'label': 'Warp', 'kind': 'builtin', 'enabled': true},
  {'label': 'Psiphon', 'kind': 'builtin', 'enabled': true},
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('com.defyx.vpn_events'),
          MockStreamHandler.inline(onListen: (_, _) {}),
        );
  });

  test('reads the network status from the core message, and nothing else', () {
    CoreNetworkStatus? read(String message) =>
        CoreNetworkStatus.fromMessage(message);
    expect(
      read('Data: Network status: international_cut'),
      CoreNetworkStatus.internationalCut,
    );
    expect(
      read('Data: Network status: udp_blocked'),
      CoreNetworkStatus.udpBlocked,
    );
    expect(read('Data: Network status: later'), CoreNetworkStatus.unknown);
    expect(read('Data: VPN failed'), isNull);
  });

  test('the network as the cause comes before any advice', () async {
    final (container, _) = await _started();
    final connection = container.read(connectionStateProvider.notifier);
    void network(CoreNetworkStatus status) =>
        container.read(coreNetworkStatusProvider.notifier).state = status;

    connection.setError(everyMethodFailed: true);
    network(CoreNetworkStatus.internationalCut);
    expect(_note(container), FailedConnectNote.abroadCut);
    network(CoreNetworkStatus.offline);
    expect(_note(container), FailedConnectNote.offline);
    network(CoreNetworkStatus.udpBlocked);
    expect(_note(container), FailedConnectNote.turnDeepScanOn);

    network(CoreNetworkStatus.internationalCut);
    connection.setConnected();
    expect(_note(container), isNull);
  });

  test('suggests Deep Scan until it is on', () async {
    final (container, settings) = await _started();
    container
        .read(connectionStateProvider.notifier)
        .setError(everyMethodFailed: true);
    expect(_note(container), FailedConnectNote.turnDeepScanOn);
    settings.toggleSetting(
      SettingsGroupId.trafficControl,
      SettingsItemId.deepScan,
    );
    expect(_note(container), isNull);
  });

  test('suggests RESET while no built-in method is on', () async {
    final (container, settings) = await _started();
    container
        .read(connectionStateProvider.notifier)
        .setError(everyMethodFailed: true);
    void toggle(String title) => settings.toggleSetting(
      SettingsGroupId.connectionMethod,
      container
          .read(settingsProvider)
          .groups[SettingsGroupId.connectionMethod]!
          .items
          .firstWhere((item) => item.title == title)
          .id,
    );

    toggle('Warp');
    expect(_note(container), FailedConnectNote.turnDeepScanOn);
    toggle('Psiphon');
    expect(_note(container), FailedConnectNote.turnBuiltInOn);
    await settings.resetToDefault();
    expect(_note(container), FailedConnectNote.turnDeepScanOn);
  });

  test('says nothing after an error of another kind', () async {
    final (container, _) = await _started();
    final connection = container.read(connectionStateProvider.notifier);
    connection.setError();
    expect(_note(container), isNull);
    connection.setDisconnected();
    expect(_note(container), isNull);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('names the switch and the button as the settings do, $locale', (
      tester,
    ) async {
      final l10n = await AppLocalizations.delegate.load(locale);
      await _pump(tester, locale, FailedConnectNote.turnDeepScanOn);
      expect(find.textContaining(l10n.settingsDeepScan), findsOneWidget);
      await _pump(tester, locale, FailedConnectNote.turnBuiltInOn);
      expect(find.textContaining(l10n.settingsResetToDefault), findsOneWidget);
      await _pump(tester, locale, FailedConnectNote.abroadCut);
      expect(find.text(l10n.networkStatusCut), findsOneWidget);
      await _pump(tester, locale, null);
      expect(find.byType(Text), findsNothing);
    });
  }
}

Future<(ProviderContainer, SettingsNotifier)> _started() =>
    startSettingsNotifier(FakeSecureStorage(), flowline: _flowline);

FailedConnectNote? _note(ProviderContainer container) =>
    container.read(failedConnectNoteProvider);

Future<void> _pump(
  WidgetTester tester,
  Locale locale,
  FailedConnectNote? note,
) => tester.pumpWidget(
  ProviderScope(
    key: ValueKey(note),
    overrides: [failedConnectNoteProvider.overrideWithValue(note)],
    child: ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (_, _) => MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: FailedConnectText()),
      ),
    ),
  ),
);
