// While an ad shows, the assistant's button is hidden, so it takes no room
// from the ad box and the next-config slider is centred again.
import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_ad_box.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_layout.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/next_config/next_config_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'goldens/golden_harness.dart';
import 'helpers/fake_secure_storage.dart';

void main() {
  tearDown(AppFeatures.debugReset);

  Future<(double, Rect)> pump(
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
        showNextConfig: true,
        onNextConfig: () async => true,
      ),
      device: GoldenDevice.phone,
      size: const Size(360, 640),
      overrides: [
        secureStorageProvider.overrideWithValue(FakeSecureStorage()),
        ...appFeatureUiOverrides,
      ],
    );
    return (
      tester.widget<MainScreenAdBox>(find.byType(MainScreenAdBox)).height,
      tester.getRect(find.byType(NextConfigSlider)),
    );
  }

  testWidgets('an ad gets the same room with the assistant as without', (
    tester,
  ) async {
    final (without, centred) = await pump(
      tester,
      assistant: false,
      showAd: true,
    );
    final (height, slider) = await pump(tester, assistant: true, showAd: true);
    expect(height, without);
    expect(slider, centred);

    final (_, beside) = await pump(tester, assistant: true, showAd: false);
    expect(beside.center.dx, lessThan(centred.center.dx));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
