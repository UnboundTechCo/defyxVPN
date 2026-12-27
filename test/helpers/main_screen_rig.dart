// MainScreen as the main-screen goldens and the one-pass check pump it.
import 'dart:convert';

import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/home/application/config_nav_due_provider.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/features/home/presentation/screens/main_screen.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../goldens/golden_harness.dart';
import 'fake_flowline_service.dart';
import 'fake_secure_storage.dart';

class _FixedStatus extends ConnectionStateNotifier {
  _FixedStatus(this.status);

  final ConnectionStatus status;

  // Starts the event listener as the real notifier does, then sets the fixed
  // status through the state setter.
  @override
  ConnectionState build() {
    super.build();
    return state = ConnectionState(
      status: status,
      // Long enough ago for the server panel to be up.
      connectedAt: status == ConnectionStatus.connected
          ? DateTime.now().subtract(configNavDelay)
          : null,
    );
  }
}

/// A user who accepted the privacy notice, so no first-run setup starts.
class _PrivacyAccepted extends AdReadinessCoordinator {
  _PrivacyAccepted() : super(initializeSdk: () async {});

  @override
  AdReadinessState build() =>
      AdReadinessState.initial().copyWith(privacyAccepted: true);
}

/// Pumps [MainScreen] on [device] with [status] fixed, for a user who
/// accepted the privacy notice, past its start-up checks (1s) and the header
/// shadow fade.
Future<void> pumpMainScreen(
  WidgetTester tester, {
  required GoldenDevice device,
  required ConnectionStatus status,
}) async {
  SharedPreferences.setMockInitialValues({
    'privacy_notice_version': PrivacyNoticeDialog.version,
  });
  PackageInfo.setMockInitialValues(
    appName: 'Defyx',
    packageName: 'p',
    version: '9.9.9',
    buildNumber: '1',
    buildSignature: '',
  );
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('com.defyx.vpn'),
    (call) async => switch (call.method) {
      'calculatePing' => 85,
      'getFlag' => 'de',
      _ => null,
    },
  );
  final prefs = await SharedPreferences.getInstance();
  final storage = FakeSecureStorage()
    ..values['flowLine'] = jsonEncode([
      {'label': 'A', 'enabled': true},
    ]);

  await pumpGolden(
    tester,
    const MainScreen(),
    device: device,
    overrides: [
      secureStorageProvider.overrideWithValue(storage),
      flowlineServiceProvider.overrideWithValue(FakeFlowlineService()),
      connectionStateProvider.overrideWith(() => _FixedStatus(status)),
      adReadinessCoordinatorProvider.overrideWith(_PrivacyAccepted.new),
      // For the team notifications, which start once it is accepted.
      languageProvider.overrideWith(() => LanguageNotifier(prefs)),
      ...appFeatureUiOverrides,
    ],
  );
  await tester.pump(const Duration(seconds: 2));
}

/// Takes the screen down and lets its timers run out.
Future<void> unmountMainScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}
