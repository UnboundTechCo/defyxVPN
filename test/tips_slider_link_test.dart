// Tips card: a tip with a link says so and opens it when tapped; one with
// an unsafe link, or any tip on TV, stays plain text.

import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/tips_host.dart';

const _longMessage =
    'This tip is much longer than the others so that it needs several '
    'lines of text inside the card, which makes the card grow taller '
    'to fit it, and shrink again for the short tips around it.';
const _link = 'https://t.me/defyxvpn_bot?start=cmp_spring_1';
const _cue = 'Tap to learn more';

void main() {
  setUpAll(loadLato);

  /// Shows [hints] in the card; returns the links it opens.
  Future<List<String>> showTips(WidgetTester tester, List<Hint> hints) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [selectedHintsProvider.overrideWith((ref) async => hints)],
        child: tipsHost(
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
        message: _longMessage,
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

    await tester.tap(find.text(_longMessage));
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
