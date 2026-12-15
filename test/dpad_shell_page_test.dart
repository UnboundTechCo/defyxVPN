// D-pad (TV remote) navigation tests for the Android TV "Missing DPad
// functionality" fixes.

import 'package:defyx_vpn/app/router/dpad_shell_page.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/dpad_test_app.dart';

const _box = dpadTestBox;

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  group('DpadShellPage', () {
    late FocusNode nav;
    late FocusNode aTop;
    late FocusNode aBottom;
    late FocusNode bTop;
    late GoRouter router;

    Page<void> page(GoRouterState state, Widget child) => DpadShellPage<void>(
      key: state.pageKey,
      transitionsBuilder: (context, animation, secondary, child) => child,
      child: Material(child: child),
    );

    /// A shell like the app's: pages fill it and a nav bar floats on top.
    Future<void> pumpShell(WidgetTester tester) async {
      nav = FocusNode(debugLabel: 'nav');
      aTop = FocusNode(debugLabel: 'aTop');
      aBottom = FocusNode(debugLabel: 'aBottom');
      bTop = FocusNode(debugLabel: 'bTop');
      for (final node in [nav, aTop, aBottom, bTop]) {
        addTearDown(node.dispose);
      }
      router = GoRouter(
        initialLocation: '/a',
        routes: [
          ShellRoute(
            builder: (context, state, child) => Scaffold(
              body: Stack(
                children: [
                  child,
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: TvFocusable(
                        focusNode: nav,
                        onTap: () {},
                        child: _box(width: 60, height: 60),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            routes: [
              GoRoute(
                path: '/a',
                pageBuilder: (context, state) => page(
                  state,
                  Column(
                    children: [
                      TvFocusable(focusNode: aTop, onTap: () {}, child: _box()),
                      const Spacer(),
                      TvFocusable(
                        focusNode: aBottom,
                        onTap: () {},
                        child: _box(),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
              GoRoute(
                path: '/b',
                pageBuilder: (context, state) => page(
                  state,
                  Align(
                    alignment: Alignment.topCenter,
                    child: TvFocusable(
                      focusNode: bTop,
                      onTap: () {},
                      child: _box(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    testWidgets('Down from the bottom of a page reaches the nav bar', (
      tester,
    ) async {
      await pumpShell(tester);

      aTop.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(aBottom.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(nav.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(aBottom.hasPrimaryFocus, isTrue);
    });

    testWidgets('Down from a control near the top of a page reaches the nav '
        'bar (like the connect button on Home)', (tester) async {
      await pumpShell(tester);
      router.go('/b');
      await tester.pumpAndSettle();

      bTop.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(nav.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(bTop.hasPrimaryFocus, isTrue);
    });

    testWidgets('focus never lands on a page covered by a pushed page', (
      tester,
    ) async {
      await pumpShell(tester);
      aBottom.requestFocus();
      await tester.pump();

      router.push('/b');
      await tester.pumpAndSettle();
      bTop.requestFocus();
      await tester.pump();

      // The hidden page A sits between B's button and the nav bar.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(nav.hasPrimaryFocus, isTrue);
      expect(aBottom.hasFocus, isFalse);

      // Page A gets its focus back once it is visible again.
      router.pop();
      await tester.pumpAndSettle();
      expect(aBottom.hasPrimaryFocus, isTrue);
    });
  });
}
