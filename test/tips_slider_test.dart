// Tips card: its height fits the tip on screen, including after the card is
// hidden and shown again (connect, then disconnect) and after swipes. A tip
// with a link says so and opens it when tapped.

import 'dart:io';

import 'package:defyx_vpn/common/dtos/hint.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/tips_widget.dart';
import 'package:defyx_vpn/shared/providers/hints_provider.dart';
import 'package:defyx_vpn/shared/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _tips = [
  Hint(title: 'Short', message: 'One line.'),
  Hint(
    title: 'Long',
    message:
        'This tip is much longer than the others so that it needs several '
        'lines of text inside the card, which makes the card grow taller '
        'to fit it, and shrink again for the short tips around it.',
  ),
  Hint(title: null, message: 'Two lines of text here, no title on this tip.'),
];

const _link = 'https://t.me/defyxvpn_bot?start=cmp_spring_1';
const _cue = 'Tap to learn more';

Widget _host({
  required bool showTips,
  Future<void> Function(String url)? onOpenLink,
}) => ScreenUtilInit(
  designSize: const Size(393, 852),
  builder: (_, _) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Stack(
        children: [
          const SizedBox.expand(),
          if (showTips)
            Positioned(
              left: 24,
              right: 24,
              bottom: 150,
              child: TipsSlider(onOpenLink: onOpenLink),
            ),
        ],
      ),
    ),
  ),
);

void main() {
  setUpAll(() async {
    // Real glyph metrics, so the measured text heights are realistic.
    final lato = FontLoader('Lato');
    for (final file in [
      'assets/fonts/Lato-Regular.ttf',
      'assets/fonts/Lato-Bold.ttf',
    ]) {
      final bytes = File(file).readAsBytesSync();
      lato.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await lato.load();
  });

  testWidgets('the card fits the tip on screen through swipes and '
      'hide/show', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [selectedHintsProvider.overrideWith((ref) async => _tips)],
    );
    addTearDown(container.dispose);

    Future<void> show(bool showTips) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _host(showTips: showTips),
        ),
      );
      await settle(tester);
    }

    Future<void> swipe() async {
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await settle(tester);
    }

    void expectFits(String step) {
      final pageView = tester.widget<PageView>(find.byType(PageView));
      final shown = pageView.controller!.page!.round();
      final viewport = tester.getRect(find.byType(PageView));
      final text = tester.getRect(find.text(_tips[shown].message));
      final card = tester.getRect(find.byType(AnimatedContainer));
      // Not cut off at the bottom...
      expect(
        text.bottom,
        lessThanOrEqualTo(viewport.bottom + 0.5),
        reason: step,
      );
      // ...and not sized for a taller tip (the 120 minimum aside).
      if (card.height > 120.5) {
        expect(text.bottom, closeTo(viewport.bottom, 1), reason: step);
      }
    }

    await show(true);
    expectFits('first show');
    await swipe();
    expectFits('swiped to the long tip');
    await swipe();
    expectFits('swiped to the third tip');

    await show(false); // Connected: no tips.
    await show(true); // Disconnected again.
    expectFits('shown again after being hidden');
    await swipe();
    expectFits('swiped after being shown again');

    await tester.pumpWidget(const SizedBox());
  });

  /// Shows [hints] in the card; returns the links it opens.
  Future<List<String>> showTips(WidgetTester tester, List<Hint> hints) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [selectedHintsProvider.overrideWith((ref) async => hints)],
        child: _host(
          showTips: true,
          onOpenLink: (url) async => opened.add(url),
        ),
      ),
    );
    await settle(tester);
    return opened;
  }

  testWidgets('a tip with a link says so, opens it when tapped, and the '
      'card fits the cue too', (tester) async {
    final opened = await showTips(tester, [
      Hint(
        title: 'Premium',
        message: _tips[1].message,
        url: _link,
        campaign: 'cmp_spring',
      ),
    ]);

    expect(find.text(_cue), findsOneWidget);
    final cueRow = tester.getRect(
      find.ancestor(of: find.text(_cue), matching: find.byType(Row)).first,
    );
    final viewport = tester.getRect(find.byType(PageView));
    expect(cueRow.bottom, closeTo(viewport.bottom, 1));

    await tester.tap(find.text(_tips[1].message));
    await settle(tester);
    expect(opened, [_link]);

    await tester.tap(find.text(_cue));
    await settle(tester);
    expect(opened, [_link, _link]);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tip whose link is not https stays plain text', (tester) async {
    final opened = await showTips(tester, const [
      Hint(title: 'Old', message: 'Not a safe link.', url: 'http://x.example'),
    ]);

    expect(find.text(_cue), findsNothing);
    await tester.tap(find.text('Not a safe link.'));
    await settle(tester);
    expect(opened, isEmpty);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on TV a tip with a link stays plain text', (tester) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final opened = await showTips(tester, const [
      Hint(title: 'Premium', message: 'Get Premium.', url: _link),
    ]);

    expect(find.text(_cue), findsNothing);
    await tester.tap(find.text('Get Premium.'));
    await settle(tester);
    expect(opened, isEmpty);

    await tester.pumpWidget(const SizedBox());
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
