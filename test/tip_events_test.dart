// F1: the tip box logs a tip shown, and skipped when swiped away within
// 3 seconds, once per tip and day, for Growth Center tips only.

import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_events.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/tips_host.dart';

const _a = Hint(message: 'Tip A', campaign: 'cmp_a');
const _b = Hint(message: 'Tip B', campaign: 'cmp_b');
const _plain = Hint(message: 'Hand-written');

void main() {
  group('TipEvents', () {
    late DateTime now;
    late List<String> logged;
    late TipEvents events;

    setUp(() {
      now = DateTime(2026, 12, 16, 9);
      logged = [];
      events = TipEvents(
        log: (name, p) => logged.add('$name ${p['campaign']} ${p['language']}'),
        clock: () => now,
      );
    });

    test('shown once a day; skipped only when swiped away quickly', () {
      events.showing(_a, 'fa');
      events.showing(_a, 'fa'); // Rebuilt: the same tip, nothing new.
      now = now.add(const Duration(seconds: 1));
      events.swipedAway();
      events.showing(_b, 'fa');
      now = now.add(const Duration(seconds: 5));
      events.swipedAway(); // Read for 5 seconds: not skipped.
      events.showing(_a, 'fa'); // Shown again today: not logged again.

      expect(logged, [
        'tip_shown cmp_a fa',
        'tip_skipped cmp_a fa',
        'tip_shown cmp_b fa',
      ]);

      now = now.add(const Duration(days: 1));
      events.hidden();
      events.showing(_a, 'ru');
      expect(logged.last, 'tip_shown cmp_a ru');
    });

    test(
      'hand-written tips are not logged, and a swipe from one is no skip',
      () {
        events.showing(_plain, 'en');
        events.swipedAway();
        events.showing(_a, 'en');
        expect(logged, ['tip_shown cmp_a en']);
      },
    );

    test('liked and muted: once a day, for the tip on screen only', () {
      events.liked(); // Nothing on screen yet.
      events.showing(_a, 'fa');
      events.liked();
      events.liked();
      events.muted();
      events.showing(_plain, 'fa');
      events.liked(); // Hand-written: not counted.
      expect(logged, [
        'tip_shown cmp_a fa',
        'tip_liked cmp_a fa',
        'tip_muted cmp_a fa',
      ]);
    });
  });

  testWidgets('the card logs the first tip, a quick swipe and the next tip', (
    tester,
  ) async {
    await loadLato();
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final logged = <String>[];
    final events = TipEvents(
      log: (name, p) => logged.add('$name ${p['campaign']}'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedHintsProvider.overrideWith((ref) async => [_a, _b]),
        ],
        child: tipsHost(showTips: true, tipEvents: events),
      ),
    );
    await settle(tester);
    expect(logged, ['tip_shown cmp_a']);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await settle(tester);
    expect(logged, ['tip_shown cmp_a', 'tip_skipped cmp_a', 'tip_shown cmp_b']);
  });
}
