// The config navigator's panel on a phone-sized screen, for its tests.

import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_panel.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_slider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _panelWidth = 310.0;

/// How far the thumb travels: the panel's width less its 16 and 22
/// paddings and the 64 wide thumb.
const configNavTravel = _panelWidth - 16 - 22 - 64;

/// Where the thumb waits, from the start of the track.
const configNavHome = ConfigNavStops.home * configNavTravel;

Widget configNavHost({
  required bool canGoBack,
  ConfigNavCount? config,
  ConfigNavCount? group,
  required Future<bool> Function(ConfigMove move) onMove,
  Locale locale = const Locale('en'),
}) => ScreenUtilInit(
  designSize: const Size(393, 852),
  builder: (_, _) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: _panelWidth,
          child: ConfigNavPanel(
            nav: ConfigNav(
              visible: true,
              canGoBack: canGoBack,
              config: config,
              group: group,
            ),
            onMove: onMove,
            tuck: 20,
          ),
        ),
      ),
    ),
  ),
);

/// Notes each move in [moves] and answers [answer].
Future<bool> Function(ConfigMove move) recordingMoves(
  List<ConfigMove> moves, {
  bool answer = true,
}) => (move) async {
  moves.add(move);
  return answer;
};

Finder get configNavThumb => find.byType(ConfigNavThumb);

/// Where the thumb is along the track, from its start.
double configNavThumbAt(WidgetTester tester) =>
    tester.getTopLeft(configNavThumb).dx -
    tester.getTopLeft(find.byType(ConfigNavSlider)).dx;

/// A 393 × 852 screen, the design size, so 1.r is one pixel.
void configNavPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> configNavFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Slides the thumb by [share] of its travel, slowly enough not to fling.
Future<void> configNavSlide(WidgetTester tester, double share) async {
  final distance = share * configNavTravel;
  final gesture = await tester.startGesture(tester.getCenter(configNavThumb));
  // Past the touch slop first: a drag starts from where it is crossed.
  await gesture.moveBy(Offset(distance.sign * 20, 0));
  var at = Duration.zero;
  for (var i = 0; i < 8; i++) {
    at += const Duration(milliseconds: 100);
    await gesture.moveBy(Offset(distance / 8, 0), timeStamp: at);
    await tester.pump();
  }
  await gesture.up(timeStamp: at + const Duration(milliseconds: 100));
  await configNavFrames(tester);
}
