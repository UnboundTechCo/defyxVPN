// Golden: the Premium page as Figma "NavMenu v2 - Premium" draws it, at
// the top and scrolled (the × gone, the button still pinned), in English
// and in Persian, on a phone with a status bar and a home bar; and at the
// top for a user who has Premium.
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_fonts.dart';
import 'golden_harness.dart';

class _SignedIn extends AuthNotifier {
  @override
  Future<AuthData> build() async => AuthData(email: '', isLoggedIn: true);
}

const _insets = EdgeInsets.only(top: 54, bottom: 34);

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  for (final (name, scroll, premium) in [
    ('top', 0.0, false),
    ('scrolled', 60.0, false),
    ('active', 0.0, true),
  ]) {
    for (final language in ['en', 'fa']) {
      final file = language == 'en' ? name : '${name}_$language';
      testWidgets('premium landing $file', (tester) async {
        await loadAppFonts();
        useAppFontFor(language);
        final router = GoRouter(
          initialLocation: DefyxVPNRoutes.premium.route,
          routes: [
            GoRoute(
              path: DefyxVPNRoutes.premium.route,
              builder: (_, _) => const PremiumLandingScreen(),
            ),
          ],
        );
        addTearDown(router.dispose);
        await pumpGolden(
          tester,
          Router.withConfig(config: router),
          device: GoldenDevice.phone,
          // Short enough that the page scrolls, as on a smaller phone.
          size: scroll > 0 ? const Size(393, 700) : null,
          insets: _insets,
          locale: Locale(language),
          overrides: [
            authProvider.overrideWith(_SignedIn.new),
            premiumStatusProvider.overrideWithValue(premium),
          ],
        );
        if (scroll > 0) {
          tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position
              .jumpTo(scroll);
          await tester.pump();
        }
        await expectLater(
          find.byType(PremiumLandingScreen),
          matchesGoldenFile(
            goldenFile('premium_landing_$file', GoldenDevice.phone),
          ),
        );
      }, skip: goldenSkip != false);
    }
  }
}
