// Golden: the nav bar as Figma "NavMenu v2" draws it — each tab selected,
// the quick menu open, and the story ring — in English and in Persian,
// where the bar keeps its left-to-right order.
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';
import '../helpers/nav_bar_harness.dart';
import 'golden_harness.dart';

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  for (final (name, route, language, overrides)
      in <(String, DefyxVPNRoutes, String, List<Override>)>[
        ('vpn', DefyxVPNRoutes.main, 'en', const []),
        ('preference', DefyxVPNRoutes.settings, 'en', const []),
        ('insights', DefyxVPNRoutes.insights, 'en', const []),
        ('speed_test', DefyxVPNRoutes.speedTest, 'en', const []),
        ('premium', DefyxVPNRoutes.premium, 'en', const []),
        (
          'menu_open',
          DefyxVPNRoutes.main,
          'en',
          [currentScreenProvider.overrideWith((ref) => AppScreen.share)],
        ),
        (
          'story',
          DefyxVPNRoutes.main,
          'en',
          [hasUnseenStoryProvider.overrideWithValue(true)],
        ),
        ('vpn_fa', DefyxVPNRoutes.main, 'fa', const []),
      ]) {
    testWidgets('nav bar $name', (tester) async {
      await loadAppFonts();
      useAppFontFor(language);
      await pumpNavBar(
        tester,
        size: GoldenDevice.phone.size,
        designSize: GoldenDevice.phone.designSize,
        at: route,
        language: language,
        overrides: overrides,
      );
      await loadAssets(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(DefyxNavBar),
        matchesGoldenFile(goldenFile('nav_bar_$name', GoldenDevice.phone)),
      );
    }, skip: goldenSkip != false);
  }
}
