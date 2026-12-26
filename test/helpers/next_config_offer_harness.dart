import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_offer.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

/// The offer of the next config on a phone-sized screen, for its tests.
class OfferHarness {
  OfferHarness._(this._tester, this._container);

  final WidgetTester _tester;
  final ProviderContainer _container;
  final moves = <ConfigMove>[];

  /// Whether the main screen, and the offer on it, is up.
  final onScreen = ValueNotifier(true);

  /// With [another] config to move to, or just the one in use.
  static Future<OfferHarness> pump(
    WidgetTester tester, {
    Locale? locale,
    bool another = true,
  }) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        configNavProvider.overrideWith(
          (ref) => ConfigNav(
            visible: another,
            offerNext: switch (ref.watch(coreConnectionQualityProvider)) {
              CoreConnectionQuality.slow => NextConfigReason.slow,
              CoreConnectionQuality.failing => NextConfigReason.failing,
              CoreConnectionQuality.dead => NextConfigReason.dead,
              _ => null,
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final harness = OfferHarness._(tester, container);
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
              home: Scaffold(body: harness._offer),
            ),
          ),
        ),
      ),
    );
    return harness;
  }

  Widget get _offer => ValueListenableBuilder(
    valueListenable: onScreen,
    builder: (_, up, _) => up
        ? ConfigNavOffer(
            onMove: (move) async {
              moves.add(move);
              return true;
            },
          )
        : const SizedBox(),
  );

  /// The core says [quality], and the screen follows.
  Future<void> say(CoreConnectionQuality quality) {
    _container.read(coreConnectionQualityProvider.notifier).state = quality;
    return _tester.pumpAndSettle();
  }

  /// Taps the toast's button that reads [label].
  Future<void> tapButton(String label) async {
    await _tester.tap(find.text(label.toUpperCase()));
    await _tester.pumpAndSettle();
  }
}
