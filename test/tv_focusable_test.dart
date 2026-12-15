// D-pad (TV remote) navigation tests for the Android TV "Missing DPad
// functionality" fixes.

import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/dpad_test_app.dart';

const _app = dpadTestApp;
const _box = dpadTestBox;

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  group('TvFocusable', () {
    testWidgets('OK activates once; key repeats and key up are swallowed', (
      tester,
    ) async {
      var taps = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(TvFocusable(focusNode: node, onTap: () => taps++, child: _box())),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      expect(taps, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.gameButtonA);
      expect(taps, 3);
    });

    testWidgets('holding OK calls onSelectLongPress instead of onTap', (
      tester,
    ) async {
      var taps = 0;
      var longPresses = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(
          TvFocusable(
            focusNode: node,
            onTap: () => taps++,
            onSelectLongPress: () => longPresses++,
            child: _box(),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      expect(longPresses, 1);
      expect(taps, 0);

      // A short press still taps, on key up.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 100));
      expect(taps, 0);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      expect(taps, 1);
      expect(longPresses, 1);

      // Android's own long-press signal: the held key starts repeating.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      expect(longPresses, 2);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 600));
      expect(longPresses, 2);
      expect(taps, 1);
    });

    testWidgets('the focus ring only shows for remote/keyboard focus', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _app(TvFocusable(focusNode: node, onTap: () {}, child: _box())),
      );
      node.requestFocus();
      await tester.pump();

      double ringOpacity() => tester
          .widget<AnimatedOpacity>(
            find.descendant(
              of: find.byType(TvFocusable),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;

      expect(ringOpacity(), 0);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await tester.pump();
      expect(ringOpacity(), 1);

      node.unfocus();
      await tester.pump();
      expect(ringOpacity(), 0);
    });
  });

  testWidgets('TvFocusRing shows while the wrapped InkWell has focus', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      _app(
        TvFocusRing(
          child: InkWell(focusNode: node, onTap: () {}, child: _box()),
        ),
      ),
    );

    double ringOpacity() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(TvFocusRing),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;

    expect(ringOpacity(), 0);
    node.requestFocus();
    await tester.pump();
    expect(ringOpacity(), 1);
    node.unfocus();
    await tester.pump();
    expect(ringOpacity(), 0);
  });
}
