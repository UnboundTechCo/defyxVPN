// The note above a list the app sorted: by what connects best, or by speed.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/apps_order_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_pump.dart';

const _best = 'Sorted by best connection';
const _speed = 'Sorted by speed';
const _builtInOpen = {'section:builtIn': true};

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  Future<void> pump(
    WidgetTester tester, {
    List<String> best = const [],
    List<String> fastest = const [],
    List<String> sortedPlans = const [],
    bool builtInSorted = false,
    Locale? locale,
    FocusNode? above,
  }) async {
    final focus = above ?? FocusNode();
    addTearDown(focus.dispose);
    await pumpMethodSections(
      tester,
      above: focus,
      expanded: _builtInOpen,
      bestMethods: best,
      fastest: fastest,
      sortedPlans: sortedPlans,
      builtInSorted: builtInSorted,
      locale: locale,
    );
  }

  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  testWidgets('says above each list what it is sorted by', (tester) async {
    await pump(tester, best: ['Alpha'], fastest: ['Gold DE', 'Gold NL']);
    final inPlan = top(tester, find.text(_speed));
    expect(inPlan, greaterThan(top(tester, find.text('GOLD'))));
    expect(inPlan, lessThan(top(tester, find.text('GERMANY'))));
    final inBuiltIn = top(tester, find.text(_best));
    expect(inBuiltIn, greaterThan(top(tester, find.text('BUILT-IN'))));
    expect(inBuiltIn, lessThan(top(tester, find.text('ALPHA'))));
  });

  testWidgets('is only above a list in that order, not the user\'s', (
    tester,
  ) async {
    const inOrder = ['Gold DE', 'Gold NL'];
    await pump(tester);
    expect(find.byType(AppsOrderNote), findsNothing);
    await pump(tester, best: ['Alpha'], fastest: ['Gold NL', 'Gold DE']);
    expect(find.text(_best), findsOneWidget);
    expect(find.text(_speed), findsNothing);
    await pump(tester, best: ['Alpha'], fastest: inOrder, builtInSorted: true);
    expect(find.text(_best), findsNothing);
    expect(find.text(_speed), findsOneWidget);
    await pump(tester, fastest: inOrder, sortedPlans: ['g']);
    expect(find.byType(AppsOrderNote), findsNothing);
  });

  testWidgets('is there in Persian', (tester) async {
    await pump(
      tester,
      best: ['Alpha'],
      fastest: ['Gold DE', 'Gold NL'],
      locale: const Locale('fa'),
    );
    expect(find.text('مرتب شده بر اساس بهترین اتصال'), findsOneWidget);
    expect(find.text('مرتب شده بر اساس سرعت'), findsOneWidget);
  });

  testWidgets('a remote passes it by', (tester) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final above = FocusNode();
    await pump(
      tester,
      best: ['Alpha'],
      fastest: ['Gold DE', 'Gold NL'],
      above: above,
    );
    above.requestFocus();
    await tester.pump();

    final passed = <double>[];
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      passed.add(FocusManager.instance.primaryFocus!.rect.top);
    }
    // The Premium section, its plan, and the two countries under the note.
    expect(passed, orderedEquals([...passed]..sort()));
    expect(passed.toSet(), hasLength(4));
    final row = find.ancestor(
      of: find.text('NETHERLANDS'),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Focus && widget.focusNode?.hasPrimaryFocus == true,
      ),
    );
    expect(row, findsOneWidget);
  });
}
