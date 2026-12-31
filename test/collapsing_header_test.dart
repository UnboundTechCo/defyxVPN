// The header of the pages under Preferences: it collapses into one bar as the
// page scrolls and stays at the top, for touch, screen readers and the remote.

import 'package:defyx_vpn/core/tv/dpad_traversal_policy.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/collapsing_header_scroll_view.dart';
import 'package:defyx_vpn/shared/layout/tone_gradient.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _rows = 30;
const _rowHeight = 60.0;

class _Page {
  int backs = 0;
  final tapped = <int>[];
}

Future<_Page> _pump(
  WidgetTester tester, {
  String language = 'en',
  double gap = 0,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final page = _Page();
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (context, _) => MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            FocusTraversalGroup(policy: DpadTraversalPolicy(), child: child!),
        home: Scaffold(
          body: CollapsingHeaderScrollView(
            title: 'Title',
            onBack: () => page.backs++,
            tone: BackgroundTone.readyToConnect,
            slivers: [
              SliverList.builder(
                itemCount: _rows,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(bottom: gap),
                  child: TvFocusable(
                    onTap: () => page.tapped.add(index),
                    child: SizedBox(
                      height: _rowHeight,
                      child: Text('Row $index'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return page;
}

final _title = find.text('Title');
final _chevron = find.byIcon(Icons.chevron_left);

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _position(tester).jumpTo(offset);
  await tester.pump();
}

/// The row that has the focus, or null while the header has it.
int? _focusedRow(WidgetTester tester) {
  for (var row = 0; row < _rows; row++) {
    final text = find.text('Row $row');
    if (text.evaluate().isEmpty) continue;
    if (Focus.of(tester.element(text)).hasPrimaryFocus) return row;
  }
  return null;
}

void main() {
  testWidgets('expanded, the title is under the chevron', (tester) async {
    await _pump(tester);
    final title = tester.getRect(_title);
    expect(title.top, greaterThanOrEqualTo(tester.getRect(_chevron).bottom));
    expect(title.left, 24);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('the title moves up beside the chevron with the scrolling', (
    tester,
  ) async {
    await _pump(tester);
    var before = tester.getRect(_title);
    for (final offset in [15.0, 30.0, 45.0, 60.0]) {
      await _scrollTo(tester, offset);
      final now = tester.getRect(_title);
      expect(now.top, lessThan(before.top));
      expect(now.left, greaterThan(before.left));
      expect(now.height, lessThan(before.height));
      before = now;
    }
  });

  testWidgets('collapsed, it stays at the top over the frosted page', (
    tester,
  ) async {
    await _pump(tester);
    await _scrollTo(tester, 400);
    final title = tester.getRect(_title);
    final chevron = tester.getRect(_chevron);
    expect(title.center.dy, moreOrLessEquals(chevron.center.dy, epsilon: 0.5));
    expect(title.left, greaterThanOrEqualTo(chevron.right));
    expect(chevron.top, greaterThanOrEqualTo(0));
    expect(find.byType(BackdropFilter), findsOneWidget);

    await _scrollTo(tester, 900);
    expect(tester.getRect(_title), title);
    expect(tester.getRect(_chevron), chevron);
  });

  testWidgets('in Persian it is mirrored', (tester) async {
    await _pump(tester, language: 'fa');
    expect(tester.getRect(_title).right, 393 - 24);
    await _scrollTo(tester, 400);
    expect(
      tester.getRect(_title).right,
      lessThanOrEqualTo(tester.getRect(_chevron).left),
    );
  });

  testWidgets('collapsed, Back works and rows behind it take no taps', (
    tester,
  ) async {
    final page = await _pump(tester);
    await _scrollTo(tester, 400);
    await tester.tap(_chevron);
    expect(page.backs, 1);
    await tester.tapAt(const Offset(350, 30));
    expect(page.tapped, isEmpty);
  });

  testWidgets('screen readers have Back and the title while collapsed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    await _scrollTo(tester, 400);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Back')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Title')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  // With a gap as wide as the note over the split tunnel's tabs, Back is nearer
  // to a row just under the bar than the row above it.
  for (final gap in [0.0, 60.0]) {
    testWidgets('the remote goes up row by row, then to Back, gap $gap', (
      tester,
    ) async {
      final page = await _pump(tester, gap: gap);
      // Straight to a row far down, just under the bar.
      const first = 8;
      final top = tester.getRect(find.text('Row 0')).top;
      await _scrollTo(tester, top + first * (_rowHeight + gap) - 62);
      Focus.of(tester.element(find.text('Row $first'))).requestFocus();
      await tester.pumpAndSettle();

      for (var row = first - 1; row >= 0; row--) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        expect(_focusedRow(tester), row);
        expect(
          tester.getRect(find.text('Row $row')).top,
          greaterThanOrEqualTo(tester.getRect(_title).bottom),
        );
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(_focusedRow(tester), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(page.backs, 1);
    });
  }
}
