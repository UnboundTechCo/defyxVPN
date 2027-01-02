import 'dart:convert';

import 'package:defyx_vpn/app/app.dart';
import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/app/ports/app_vpn_ui.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_address.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tray_state_sync.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_secure_storage.dart';
import 'plans_on_demand_api.dart';
import 'selling_premium_api.dart';

/// The whole app as main.dart starts it: new on a phone, for a customer who
/// is signed in, or not. Only what a test has no device for stands in: the core
/// behind the method channel, the key store and the Premium server.
///
/// One per test file: the app has one VPN, set up when it is first asked for.
class WholeApp {
  WholeApp._(this._tester);

  static const _vpn = MethodChannel('com.defyx.vpn');
  static const _progress = EventChannel('com.defyx.progress_events');

  final WidgetTester _tester;
  final premium = PlansOnDemandApi();
  final _storage = FakeSecureStorage();
  final _calls = <MethodCall>[];
  late final MockStreamHandlerEventSink _core;

  /// Opens the app, whose server sends [methods], past its splash screen.
  static Future<WholeApp> open(
    WidgetTester tester, {
    required List<Map<String, Object>> methods,
    bool signedIn = true,
  }) async {
    final app = WholeApp._(tester);
    if (signedIn) app._storage.values[premiumTokenKey] = 'token';
    app
      .._standInForPhone()
      .._standInForCore(methods);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith(() => LanguageNotifier(prefs)),
          hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
          currentRouteOverride,
          appVpnUiOverride,
          ...appFeatureUiOverrides,
          secureStorageProvider.overrideWithValue(app._storage),
          premiumApiServiceProvider.overrideWith(
            () => SellingPremiumApiNotifier(app.premium),
          ),
        ],
        child: const App(),
      ),
    );
    await app.wait(const Duration(seconds: 4));
    return app;
  }

  TestDefaultBinaryMessenger get _messenger =>
      _tester.binding.defaultBinaryMessenger;

  void _standInForPhone() {
    // The same on every computer the tests run on.
    VpnTunnelManager.platformOverride = 'android';
    addTearDown(() => VpnTunnelManager.platformOverride = null);
    TelemetryConsent.isDesktopOverride = false;
    DesktopTrayStateSync.platformOverride = false;
    DesktopAddress.platformOverride = false;
    _tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(_tester.view.reset);
    dotenv.loadFromString(envString: 'UPDATE_FLOWLINE_PERIOD=100');
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Defyx',
      packageName: 'de.unboundtech.defyxvpn',
      version: '9.9.9',
      buildNumber: '99',
      buildSignature: '',
    );
    _messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (_) async => ['wifi'],
    );
    for (final silent in [
      'com.defyx.vpn_events',
      'dev.fluttercommunity.plus/connectivity_status',
      'dev.fluttercommunity.plus/charging',
    ]) {
      _messenger.setMockStreamHandler(
        EventChannel(silent),
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
    }
  }

  void _standInForCore(List<Map<String, Object>> methods) {
    _messenger
      ..setMockMethodCallHandler(_vpn, (call) async {
        _calls.add(call);
        return switch (call.method) {
          'getFlowLine' => jsonEncode({'flowLine': methods}),
          // A file holds its text as it is, without a seal.
          'decodeAndVerifyFlowline' => (call.arguments as Map)['flowLine'],
          'prepareVPN' ||
          'grantVpnPermission' ||
          'connect' ||
          'isTunnelRunning' => true,
          // Asked on Linux and Windows only, before anything else.
          'verifyGateway' => true,
          'calculatePing' => 85,
          'getFlag' => 'nl',
          _ => null,
        };
      })
      ..setMockStreamHandler(
        _progress,
        MockStreamHandler.inline(
          onListen: (_, sink) {
            _core = sink;
          },
        ),
      );
  }

  /// The methods the core got at the last connect, the first to try first.
  List<String> get methodsToTry {
    final start = _calls.lastWhere((call) => call.method == 'startVPN');
    return ((start.arguments as Map)['pattern'] as String).split(',');
  }

  /// Lets [time] pass, frame by frame.
  Future<void> wait(Duration time) async {
    const frame = Duration(milliseconds: 100);
    for (var passed = Duration.zero; passed < time; passed += frame) {
      await _tester.pump(frame);
    }
  }

  Future<void> tap(Finder finder) async {
    await _tester.ensureVisible(finder);
    await _tester.pump();
    await _tester.tap(finder);
    await wait(const Duration(seconds: 1));
  }

  Future<void> openTab(AppScreen screen) => tap(
    find.byWidgetPredicate(
      (widget) => widget is DefyxNavItem && widget.screen == screen,
    ),
  );

  /// Sends [lines] to the app, as the core does while it connects.
  Future<void> core(List<String> lines) async {
    for (final line in lines) {
      _core.success('Data: $line');
      await _tester.pump(const Duration(milliseconds: 50));
    }
  }
}
