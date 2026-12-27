// The note above a list the app sorted: by what connects best, or by speed.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/apps_order_note.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_handle.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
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

  for (final (language, best, speed) in [
    ('en', _best, _speed),
    ('fa', 'مرتب شده بر اساس بهترین اتصال', 'مرتب شده بر اساس سرعت'),
  ]) {
    testWidgets('starts where the rows under it start, $language', (
      tester,
    ) async {
      await pump(
        tester,
        best: ['Alpha'],
        fastest: ['Gold DE', 'Gold NL'],
        locale: Locale(language),
      );

      /// How far [finder] is from the side the language starts at.
      double start(Finder finder) => language == 'fa'
          ? tester.getRect(find.byType(Scaffold)).right -
                tester.getRect(finder).right
          : tester.getRect(finder).left;
      Finder handleOf(String method) => find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is SettingsItemWidget && widget.item.id == method,
        ),
        matching: find.byType(SettingsItemDragHandle),
      );
      final inPlan = start(find.text(speed));
      final inBuiltIn = start(find.text(best));
      expect(inPlan, moreOrLessEquals(start(handleOf('Gold DE'))));
      expect(inBuiltIn, moreOrLessEquals(start(handleOf('Alpha'))));
      expect(inPlan, greaterThan(inBuiltIn));
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits on a small phone, $locale', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await loadAppFonts();
      useAppFontFor(locale.languageCode);
      await pump(
        tester,
        best: ['Alpha'],
        fastest: ['Gold DE', 'Gold NL'],
        locale: locale,
      );
      final notes = find.descendant(
        of: find.byType(AppsOrderNote),
        matching: find.byType(RichText),
      );
      expect(notes, findsNWidgets(2));
      for (final note in tester.renderObjectList<RenderParagraph>(notes)) {
        expect(note.didExceedMaxLines, isFalse);
      }
    });
  }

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
