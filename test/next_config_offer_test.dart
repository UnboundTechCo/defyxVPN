// The offer of the next config while the core finds the connection bad:
// once each time it turns so, gone once it isn't.
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_offer.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:defyx_vpn/l10n/app_localizations_fa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/next_config_offer_harness.dart';

final _en = AppLocalizationsEn();

Finder get _toast => find.text(_en.slowConnectionOffer);
Finder get _deadToast => find.text(_en.deadConnectionOffer);

void main() {
  testWidgets('offers the next config once each time it turns slow', (
    tester,
  ) async {
    final offer = await OfferHarness.pump(tester);
    expect(_toast, findsNothing);

    await offer.say(CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget);
    await offer.tapButton(_en.slowConnectionNotNow);
    expect(_toast, findsNothing);

    await offer.say(CoreConnectionQuality.slow);
    expect(_toast, findsNothing, reason: 'the core said slow again');

    await offer.say(CoreConnectionQuality.ok);
    await offer.say(CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget, reason: 'it turned slow again');
    expect(offer.moves, isEmpty);
    await tester.pump(ConfigNavOffer.showFor);
    await tester.pumpAndSettle();
    expect(_toast, findsNothing, reason: 'it goes after a while');
  });

  testWidgets('Next config moves, and an ok takes the offer away', (
    tester,
  ) async {
    final offer = await OfferHarness.pump(tester);
    await offer.say(CoreConnectionQuality.slow);
    await offer.tapButton(_en.slowConnectionNext);
    expect(offer.moves, [ConfigMove.nextConfig]);
    expect(_toast, findsNothing);

    await offer.say(CoreConnectionQuality.unknown);
    await offer.say(CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget);
    await offer.say(CoreConnectionQuality.ok);
    expect(_toast, findsNothing);
  });

  testWidgets('a dead connection\'s offer replaces the slow one and stays', (
    tester,
  ) async {
    final offer = await OfferHarness.pump(tester);
    await offer.say(CoreConnectionQuality.slow);
    await offer.say(CoreConnectionQuality.dead);
    expect(_toast, findsNothing);
    expect(_deadToast, findsOneWidget);

    await tester.pump(ConfigNavOffer.showFor * 2);
    await tester.pumpAndSettle();
    expect(_deadToast, findsOneWidget, reason: 'nothing works until a move');
    await offer.tapButton(_en.slowConnectionNext);
    expect(offer.moves, [ConfigMove.nextConfig]);
    expect(_deadToast, findsNothing);
  });

  testWidgets('a dead connection that works again takes its offer away', (
    tester,
  ) async {
    final offer = await OfferHarness.pump(tester);
    await offer.say(CoreConnectionQuality.dead);
    expect(_deadToast, findsOneWidget);
    await offer.say(CoreConnectionQuality.ok);
    expect(_deadToast, findsNothing);
  });

  testWidgets('back on the main screen, a slow spell offered is not again', (
    tester,
  ) async {
    final offer = await OfferHarness.pump(tester);
    await offer.say(CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget);

    offer.onScreen.value = false;
    await tester.pumpAndSettle();
    expect(_toast, findsNothing, reason: 'it goes with the main screen');
    offer.onScreen.value = true;
    await tester.pumpAndSettle();
    expect(_toast, findsNothing, reason: 'this slow spell was offered');
  });

  testWidgets('reads in Persian, right to left, with nothing cut off', (
    tester,
  ) async {
    final fa = AppLocalizationsFa();
    final offer = await OfferHarness.pump(tester, locale: const Locale('fa'));
    await offer.say(CoreConnectionQuality.dead);
    expect(find.text(fa.deadConnectionOffer), findsOneWidget);
    expect(tester.takeException(), isNull);
    await offer.say(CoreConnectionQuality.slow);
    expect(find.text(fa.slowConnectionOffer), findsOneWidget);
    expect(find.text(fa.slowConnectionNext), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(fa.slowConnectionOffer))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    await offer.say(CoreConnectionQuality.ok);
  });
}
