// The bubble over the config navigator: while the thumb is dragged onward it
// follows it and counts the configs, then the groups. It stays while the
// move starts.
import 'dart:async';

import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/config_nav_harness.dart';

final _bubble = find.byKey(const ValueKey('config-nav-bubble'));

Future<TestGesture> _hold(
  WidgetTester tester, {
  required bool canGoBack,
  bool counted = true,
}) async {
  configNavPhone(tester);
  await tester.pumpWidget(
    configNavHost(
      canGoBack: canGoBack,
      config: counted ? (at: 2, of: 5) : null,
      group: counted ? (at: 1, of: 3) : null,
      onMove: recordingMoves([], answer: false),
    ),
  );
  expect(_bubble, findsNothing);
  return tester.startGesture(tester.getCenter(configNavThumb));
}

/// Drags on by [share] of the travel and lets the bubble fade.
Future<void> _drag(
  WidgetTester tester,
  TestGesture gesture,
  double share,
) async {
  await gesture.moveBy(Offset(share * configNavTravel, 0));
  await tester.pumpAndSettle();
}

void main() {
  for (final canGoBack in [false, true]) {
    testWidgets('counts the configs, then the groups, over the thumb'
        '${canGoBack ? ', with PRV' : ''}', (tester) async {
      final gesture = await _hold(tester, canGoBack: canGoBack);
      await gesture.moveBy(const Offset(20, 0)); // The touch slop.

      await _drag(tester, gesture, 0.45);
      expect(find.text('2/5'), findsOneWidget);
      final panel = tester.getRect(find.byType(ConfigNavPanel));
      final first = tester.getRect(_bubble);
      expect(first.bottom, lessThan(panel.top));
      expect(first.center.dx, closeTo(tester.getCenter(configNavThumb).dx, 1));

      await _drag(tester, gesture, 0.4);
      expect(find.text('2/5'), findsNothing);
      expect(find.text('1/3'), findsOneWidget);
      final second = tester.getRect(_bubble);
      expect(second.center.dx, greaterThan(first.center.dx));
      expect(second.center.dx, closeTo(tester.getCenter(configNavThumb).dx, 1));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_bubble, findsNothing);
    });
  }

  testWidgets('stays while the move starts and goes when it is refused', (
    tester,
  ) async {
    configNavPhone(tester);
    final answer = Completer<bool>();
    await tester.pumpWidget(
      configNavHost(
        canGoBack: true,
        config: (at: 2, of: 499),
        onMove: (_) => answer.future,
      ),
    );

    await configNavSlide(tester, 0.45);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('2/499'), findsOneWidget);

    answer.complete(false);
    await tester.pumpAndSettle();
    expect(_bubble, findsNothing);
  });

  testWidgets('fades in', (tester) async {
    final gesture = await _hold(tester, canGoBack: false);
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final fade = tester.widget<FadeTransition>(
      find.ancestor(of: _bubble, matching: find.byType(FadeTransition)).first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('none on the way back, nor without a count', (tester) async {
    var gesture = await _hold(tester, canGoBack: true);
    await gesture.moveBy(const Offset(-20, 0));
    await _drag(tester, gesture, -0.18);
    expect(_bubble, findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();

    gesture = await _hold(tester, canGoBack: false, counted: false);
    await gesture.moveBy(const Offset(20, 0));
    await _drag(tester, gesture, 1 / 2);
    expect(_bubble, findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
  });
}
