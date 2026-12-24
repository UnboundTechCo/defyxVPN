// The offer of the next config while the core finds the connection slow or
// dead: once each time it turns so, gone once it isn't.
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_offer.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:defyx_vpn/l10n/app_localizations_fa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

final _en = AppLocalizationsEn();

class _Offer {
  _Offer(this.container);
  final ProviderContainer container;
  final moves = <ConfigMove>[];

  /// Whether the main screen, and the offer on it, is up.
  final onScreen = ValueNotifier(true);

  set quality(CoreConnectionQuality quality) =>
      container.read(coreConnectionQualityProvider.notifier).state = quality;
}

Future<_Offer> _pump(WidgetTester tester, {Locale? locale}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      configNavProvider.overrideWith(
        (ref) => ConfigNav(
          visible: true,
          offerNext: switch (ref.watch(coreConnectionQualityProvider)) {
            CoreConnectionQuality.slow => NextConfigReason.slow,
            CoreConnectionQuality.dead => NextConfigReason.dead,
            _ => null,
          },
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final offer = _Offer(container);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder(
                valueListenable: offer.onScreen,
                builder: (_, up, _) => up
                    ? ConfigNavOffer(
                        onMove: (move) async {
                          offer.moves.add(move);
                          return true;
                        },
                      )
                    : const SizedBox(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return offer;
}

/// The core says [quality], and the screen follows.
Future<void> _say(
  WidgetTester tester,
  _Offer offer,
  CoreConnectionQuality quality,
) {
  offer.quality = quality;
  return tester.pumpAndSettle();
}

Finder get _toast => find.text(_en.slowConnectionOffer);
Finder get _deadToast => find.text(_en.deadConnectionOffer);

void main() {
  testWidgets('offers the next config once each time it turns slow', (
    tester,
  ) async {
    final offer = await _pump(tester);
    expect(_toast, findsNothing);

    await _say(tester, offer, CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget);
    await tester.tap(find.text(_en.slowConnectionNotNow.toUpperCase()));
    await tester.pumpAndSettle();
    expect(_toast, findsNothing);

    await _say(tester, offer, CoreConnectionQuality.slow);
    expect(_toast, findsNothing, reason: 'the core said slow again');

    await _say(tester, offer, CoreConnectionQuality.ok);
    await _say(tester, offer, CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget, reason: 'it turned slow again');
    expect(offer.moves, isEmpty);
    await tester.pump(ConfigNavOffer.showFor);
    await tester.pumpAndSettle();
    expect(_toast, findsNothing, reason: 'it goes after a while');
  });

  testWidgets('Next config moves, and an ok takes the offer away', (
    tester,
  ) async {
    final offer = await _pump(tester);
    await _say(tester, offer, CoreConnectionQuality.slow);
    await tester.tap(find.text(_en.slowConnectionNext.toUpperCase()));
    await tester.pumpAndSettle();
    expect(offer.moves, [ConfigMove.nextConfig]);
    expect(_toast, findsNothing);

    await _say(tester, offer, CoreConnectionQuality.unknown);
    await _say(tester, offer, CoreConnectionQuality.slow);
    expect(_toast, findsOneWidget);
    await _say(tester, offer, CoreConnectionQuality.ok);
    expect(_toast, findsNothing);
  });

  testWidgets('a dead connection\'s offer replaces the slow one and stays', (
    tester,
  ) async {
    final offer = await _pump(tester);
    await _say(tester, offer, CoreConnectionQuality.slow);
    await _say(tester, offer, CoreConnectionQuality.dead);
    expect(_toast, findsNothing);
    expect(_deadToast, findsOneWidget);

    await tester.pump(ConfigNavOffer.showFor * 2);
    await tester.pumpAndSettle();
    expect(_deadToast, findsOneWidget, reason: 'nothing works until a move');
    await tester.tap(find.text(_en.slowConnectionNext.toUpperCase()));
    await tester.pumpAndSettle();
    expect(offer.moves, [ConfigMove.nextConfig]);
    expect(_deadToast, findsNothing);
  });

  testWidgets('a dead connection that works again takes its offer away', (
    tester,
  ) async {
    final offer = await _pump(tester);
    await _say(tester, offer, CoreConnectionQuality.dead);
    expect(_deadToast, findsOneWidget);
    await _say(tester, offer, CoreConnectionQuality.ok);
    expect(_deadToast, findsNothing);
  });

  testWidgets('back on the main screen, a slow spell offered is not again', (
    tester,
  ) async {
    final offer = await _pump(tester);
    await _say(tester, offer, CoreConnectionQuality.slow);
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
    final offer = await _pump(tester, locale: const Locale('fa'));
    await _say(tester, offer, CoreConnectionQuality.dead);
    expect(find.text(fa.deadConnectionOffer), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _say(tester, offer, CoreConnectionQuality.slow);
    expect(find.text(fa.slowConnectionOffer), findsOneWidget);
    expect(find.text(fa.slowConnectionNext), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(fa.slowConnectionOffer))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    await _say(tester, offer, CoreConnectionQuality.ok);
  });
}
