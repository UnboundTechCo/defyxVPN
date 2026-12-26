// While an ad shows, the assistant's button and the config navigator are
// hidden: the assistant takes no room from the ad box, and the navigator comes
// back to its place over the nav bar once the ad is gone.
import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_ad_box.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_layout.dart';
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'goldens/golden_harness.dart';
import 'helpers/fake_secure_storage.dart';

void main() {
  tearDown(AppFeatures.debugReset);

  Future<(double, Rect?)> pump(
    WidgetTester tester, {
    required bool assistant,
    required bool showAd,
  }) async {
    AppFeatures.debugAssistant = assistant;
    SharedPreferences.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.defyx.vpn'),
      (_) async => null,
    );
    await pumpGolden(
      tester,
      MainScreenLayout(
        key: UniqueKey(),
        onConnect: () {},
        onSecretTap: () {},
        onPingRefresh: () {},
        dinoGame: null,
        showAd: showAd,
        adsWidget: const SizedBox.expand(),
        showHeaderShadow: false,
        configNav: const ConfigNav(visible: true),
        onMove: (_) async => true,
      ),
      device: GoldenDevice.phone,
      size: const Size(360, 640),
      overrides: [
        secureStorageProvider.overrideWithValue(FakeSecureStorage()),
        ...appFeatureUiOverrides,
      ],
    );
    final navigator = find.byType(ConfigNavPanel);
    return (
      tester.widget<MainScreenAdBox>(find.byType(MainScreenAdBox)).height,
      navigator.evaluate().isEmpty ? null : tester.getRect(navigator),
    );
  }

  testWidgets('an ad gets the same room with the assistant as without', (
    tester,
  ) async {
    final (without, underAd) = await pump(
      tester,
      assistant: false,
      showAd: true,
    );
    expect(underAd, isNull);
    final (height, navigator) = await pump(
      tester,
      assistant: true,
      showAd: true,
    );
    expect(height, without);
    expect(navigator, isNull);

    final (_, alone) = await pump(tester, assistant: false, showAd: false);
    final (_, beside) = await pump(tester, assistant: true, showAd: false);
    expect(beside, isNotNull);
    expect(beside, alone);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
