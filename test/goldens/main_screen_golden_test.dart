// Golden: the whole MainScreen (header, shield, tips, ad box) for a user who
// has accepted the privacy notice, disconnected and connected, on a phone
// and a TV. Pins its look before main_screen.dart is split.
import 'dart:convert';

import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:defyx_vpn/features/home/presentation/screens/main_screen.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_flowline_service.dart';
import '../helpers/fake_secure_storage.dart';
import 'golden_harness.dart';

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
      connectedAt: status == ConnectionStatus.connected ? DateTime.now() : null,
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

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  for (final device in GoldenDevice.values) {
    for (final status in [
      ConnectionStatus.disconnected,
      ConnectionStatus.connected,
    ]) {
      testWidgets('${status.name} on ${device.name}', (tester) async {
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
        // Past the start-up checks (1s) and the header shadow fade.
        await tester.pump(const Duration(seconds: 2));
        await loadAssets(tester);
        await tester.pump(const Duration(milliseconds: 500));
        await expectLater(
          find.byType(MainScreen),
          matchesGoldenFile(goldenFile('main_screen_${status.name}', device)),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }, skip: goldenSkip != false);
    }
  }
}
