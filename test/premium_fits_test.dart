// The Premium page and the list of plans in every language, from a small
// phone to a desktop: nothing overflows and no words are cut off.
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_parts.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_options.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/plans_on_demand_api.dart';
import 'helpers/premium_landing_harness.dart';
import 'helpers/premium_page_harness.dart';
import 'helpers/selling_premium_api.dart';

const _screens = <(String, Size)>[
  ('small phone', Size(320, 568)),
  ('phone', Size(360, 780)),
  ('tablet', Size(768, 1024)),
  ('tv', Size(960, 540)),
  ('desktop', Size(1440, 900)),
];

/// The words on the page that don't fit where they are.
List<String> _cutOff() => [
  for (final element in find.byType(RichText).evaluate())
    if (element.renderObject case final RenderParagraph text
        when text.didExceedMaxLines ||
            text.textSize.height > text.size.height + 0.5)
      text.text.toPlainText(),
];

void main() {
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);

  for (final locale in AppLocalizations.supportedLocales) {
    for (final (name, size) in _screens) {
      testWidgets('$locale on a $name', (tester) async {
        await loadAppFonts();
        useAppFontFor(locale.languageCode);
        for (final premium in [false, true]) {
          await pumpPremium(
            tester,
            premiumRouter(DefyxVPNRoutes.premium.route),
            loggedIn: true,
            premium: premium,
            size: size,
            locale: locale,
          );
          expect(_cutOff(), isEmpty);
          for (final badge in find.byType(PremiumFeatureBadge).evaluate()) {
            final box = tester.getRect(find.byWidget(badge.widget));
            expect(box.left, greaterThanOrEqualTo(0));
            expect(box.right, lessThanOrEqualTo(size.width));
          }
        }

        final api = PlansOnDemandApi();
        await pumpPremiumPage(
          tester,
          Scaffold(body: PremiumPlanSelect(navigateToDetails: () {})),
          size: size,
          locale: locale,
          overrides: [
            premiumApiServiceProvider.overrideWith(
              () => SellingPremiumApiNotifier(api),
            ),
          ],
        );
        await tester.pump();
        api.fail();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final l10n = lookupAppLocalizations(locale);
        expect(find.text(l10n.premiumPlansLoadFailed), findsOneWidget);
        expect(find.text(l10n.premiumPlansRetry), findsOneWidget);
        expect(_cutOff(), isEmpty);
      });
    }
  }
}
