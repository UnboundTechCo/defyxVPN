// The note above a list the app sorted by what connects best.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/best_first_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_pump.dart';

const _note = 'Sorted by best connection';
const _builtInOpen = {'section:builtIn': true};

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  Future<void> pump(
    WidgetTester tester, {
    List<String> best = const [],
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
      sortedPlans: sortedPlans,
      builtInSorted: builtInSorted,
      locale: locale,
    );
  }

  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  testWidgets('is above a plan\'s countries and the built-in methods', (
    tester,
  ) async {
    await pump(tester, best: ['Gold DE', 'Alpha']);
    expect(find.text(_note), findsNWidgets(2));
    final inPlan = top(tester, find.text(_note).first);
    expect(inPlan, greaterThan(top(tester, find.text('GOLD'))));
    expect(inPlan, lessThan(top(tester, find.text('GERMANY'))));
    final inBuiltIn = top(tester, find.text(_note).last);
    expect(inBuiltIn, greaterThan(top(tester, find.text('BUILT-IN'))));
    expect(inBuiltIn, lessThan(top(tester, find.text('ALPHA'))));
  });

  testWidgets('is only where the best is on top and the user sorted nothing', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(_note), findsNothing);
    await pump(tester, best: ['Gold NL', 'Alpha']);
    expect(find.text(_note), findsOneWidget);
    await pump(tester, best: ['Gold DE', 'Alpha'], builtInSorted: true);
    expect(find.text(_note), findsOneWidget);
    await pump(tester, best: ['Gold DE'], sortedPlans: ['g']);
    expect(find.text(_note), findsNothing);
  });

  testWidgets('is there in Persian', (tester) async {
    await pump(tester, best: ['Alpha'], locale: const Locale('fa'));
    expect(find.text(_note), findsNothing);
    expect(find.byType(BestFirstNote), findsOneWidget);
    expect(find.text('مرتب شده بر اساس بهترین اتصال'), findsOneWidget);
  });

  testWidgets('a remote passes it by', (tester) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final above = FocusNode();
    await pump(tester, best: ['Gold DE', 'Alpha'], above: above);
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
