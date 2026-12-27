// The config navigator's place over the nav bar: away just after a connect
// and while an ad shows, and unseen at first as it slides up, with nothing below the middle of the bar.
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_layer.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/config_nav_harness.dart';

final _panel = find.byType(ConfigNavPanel);

Future<void> _pump(
  WidgetTester tester, {
  required bool connected,
  required bool adShowing,
  bool waiting = false,
}) {
  configNavPhone(tester);
  final nav = ConfigNav(visible: connected, waiting: waiting);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        configNavProvider.overrideWithValue(nav),
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ConfigNavLayer(
            nav: nav,
            adShowing: adShowing,
            onMove: recordingMoves([]),
          ),
        ),
      ),
    ),
  );
}

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.ancestor(of: _panel, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

void main() {
  testWidgets('stays away while an ad shows and rises once it is gone', (
    tester,
  ) async {
    await _pump(tester, connected: true, adShowing: true);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);

    await _pump(tester, connected: true, adShowing: false);
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);

    await _pump(tester, connected: true, adShowing: true);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
  });

  testWidgets('holds back just after a connect, then rises', (tester) async {
    await _pump(tester, connected: true, adShowing: false, waiting: true);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);

    await _pump(tester, connected: true, adShowing: false);
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);
  });

  testWidgets('slides up unseen at first, cut off at the middle of the bar', (
    tester,
  ) async {
    await _pump(tester, connected: false, adShowing: false);
    await tester.pumpAndSettle();
    await _pump(tester, connected: true, adShowing: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(_opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(_opacity(tester), inExclusiveRange(0, 1));

    final moving = tester.getRect(_panel);
    final clip = find
        .ancestor(of: _panel, matching: find.byType(ClipRect))
        .first;
    final box = tester.renderObject<RenderClipRect>(clip);
    final cut = box.localToGlobal(box.clipper!.getClip(box.size).bottomLeft);
    final barMiddle = 852 - NavBarMetrics.barMiddle(tester.element(clip));
    expect(cut.dy, closeTo(barMiddle, 0.5));
    expect(moving.bottom, greaterThan(cut.dy), reason: 'still on its way up');

    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
    expect(tester.getRect(_panel).bottom, closeTo(cut.dy, 0.5));
  });
}
