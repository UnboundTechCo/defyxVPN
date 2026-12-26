// The offer of another config on a connection that is up but gives the apps
// no answers, without another config, and with the app in the background.
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_offer.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:defyx_vpn/l10n/app_localizations_fa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/next_config_offer_harness.dart';

final _en = AppLocalizationsEn();

void main() {
  testWidgets('a connection that fails the apps is offered until answered', (
    tester,
  ) async {
    final offer = await OfferHarness.pump(tester);
    await offer.say(CoreConnectionQuality.failing);
    final toast = find.text(_en.failingConnectionOffer);
    expect(toast, findsOneWidget);

    await tester.pump(ConfigNavOffer.showFor * 2);
    await tester.pumpAndSettle();
    expect(toast, findsOneWidget, reason: 'the apps get nothing until a move');
    await offer.tapButton(_en.slowConnectionNext);
    expect(offer.moves, [ConfigMove.nextConfig]);
    expect(toast, findsNothing);
  });

  for (final (quality, text) in [
    (CoreConnectionQuality.slow, _en.slowConnectionAgain),
    (CoreConnectionQuality.failing, _en.failingConnectionAgain),
    (CoreConnectionQuality.dead, _en.deadConnectionAgain),
  ]) {
    testWidgets('${quality.name}, with no other config: connect again', (
      tester,
    ) async {
      final offer = await OfferHarness.pump(tester, another: false);
      await offer.say(quality);
      expect(find.text(text), findsOneWidget);
      expect(find.text(_en.slowConnectionNext.toUpperCase()), findsNothing);
      await offer.tapButton(_en.connectAgain);
      expect(offer.moves, [ConfigMove.nextConfig]);
    });
  }

  testWidgets('in the background it waits for the user to be back', (
    tester,
  ) async {
    void goTo(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);

    final offer = await OfferHarness.pump(tester);
    goTo([
      AppLifecycleState.resumed,
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await offer.say(CoreConnectionQuality.slow);
    await tester.pump(ConfigNavOffer.showFor * 2);
    await tester.pumpAndSettle();

    goTo([
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pumpAndSettle();
    expect(find.text(_en.slowConnectionOffer), findsOneWidget);
    await offer.say(CoreConnectionQuality.ok);
  });

  testWidgets('a connection fine again by then offers nothing', (tester) async {
    final offer = await OfferHarness.pump(tester);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await offer.say(CoreConnectionQuality.dead);
    await offer.say(CoreConnectionQuality.ok);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(_en.deadConnectionOffer), findsNothing);
  });

  testWidgets('reads in Persian with nothing cut off', (tester) async {
    final fa = AppLocalizationsFa();
    final offer = await OfferHarness.pump(
      tester,
      locale: const Locale('fa'),
      another: false,
    );
    await offer.say(CoreConnectionQuality.failing);
    expect(find.text(fa.failingConnectionAgain), findsOneWidget);
    expect(find.text(fa.connectAgain), findsOneWidget);
    expect(tester.takeException(), isNull);
    await offer.say(CoreConnectionQuality.ok);
  });
}
