// The whole app on the day a customer installs it, from the privacy notice
// on. No other test builds the real App, so this one notices a part that is
// no longer hooked up to it.
import 'package:defyx_vpn/app/bootstrap/channel_invite_trigger.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_button.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/sorted_methods.dart';
import 'helpers/whole_app.dart';

/// What the core says while the first country fails and the second connects.
const _secondCountryConnects = [
  'VPN connecting',
  'Config Numbers: 8',
  'Config label: Gold DE',
  'Config index: 1',
  'VPN item starting',
  'VPN 1 item failed',
  'VPN group failed',
  'Config label: Gold NL',
  'Config index: 2',
  'VPN item starting',
  'VPN connected',
];

const _otherMethods = ['Gold sos', 'Silver FI', 'Silver SE', 'A', 'B'];

const _plan = PlansResponse(
  id: 7,
  name: 'Three months',
  description: 'Every location.',
  durationDays: 90,
  bandwidthLimit: 40,
  price: 10,
  internationalPriceMultiplier: 1.5,
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('invites to Telegram after the first connect, starts with the '
      'country that worked, and loads the plans on a second try', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final connect = find.byType(ConnectionButton);
    final invite = find.text(l10n.channelInviteTitle);
    final sorted = find.text(l10n.settingsMethodsFastestFirst);

    /// The countries of the plan Gold, from the top of the list down.
    List<String> countries() {
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      return ['GERMANY', 'NETHERLANDS', 'UNITED STATES']
        ..sort((a, b) => top(a).compareTo(top(b)));
    }

    final app = await WholeApp.open(tester, methods: sortedMethodsFlowline);
    await app.tap(find.text(l10n.gotIt));

    await app.tap(connect);
    expect(app.methodsToTry, [
      ...['Gold DE', 'Gold NL', 'Gold US'],
      ..._otherMethods,
    ]);
    await app.core(_secondCountryConnects);
    expect(invite, findsNothing);
    await app.wait(ChannelInviteTrigger.delay);
    expect(invite, findsOneWidget);
    await app.tap(find.text(l10n.channelInviteDismiss));

    // Nothing moves under the connection.
    await app.openTab(AppScreen.settings);
    await app.tap(find.text('GOLD'));
    expect(countries(), ['GERMANY', 'NETHERLANDS', 'UNITED STATES']);

    await app.openTab(AppScreen.home);
    await app.tap(connect);
    await app.openTab(AppScreen.settings);
    expect(countries(), ['NETHERLANDS', 'UNITED STATES', 'GERMANY']);
    expect(sorted, findsOneWidget);

    await app.openTab(AppScreen.home);
    await app.tap(connect);
    expect(app.methodsToTry, [
      ...['Gold NL', 'Gold US', 'Gold DE'],
      ..._otherMethods,
    ]);
    await app.tap(connect);
    expect(invite, findsNothing);

    await app.openTab(AppScreen.premium);
    expect(find.text(l10n.premiumFeatureFewerDrops), findsOneWidget);
    await app.tap(find.text(l10n.premiumLetsExplore));
    app.premium.fail();
    await app.wait(const Duration(seconds: 1));
    expect(find.text(l10n.premiumPlansLoadFailed), findsOneWidget);
    await app.tap(find.text(l10n.premiumPlansRetry));
    app.premium.answer([_plan]);
    await app.wait(const Duration(seconds: 1));
    expect(find.text(l10n.premiumPlansLoadFailed), findsNothing);
    expect(find.text(_plan.name), findsOneWidget);
  });
}
