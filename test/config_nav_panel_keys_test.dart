// The config navigator by tap, remote and screen reader, and in Farsi.

import 'dart:async';

import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_slider.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/config_nav_harness.dart';

void main() {
  testWidgets('a tap is the next config; a refusal brings the thumb home', (
    tester,
  ) async {
    configNavPhone(tester);
    final answer = Completer<bool>();
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(
        canGoBack: true,
        onMove: (move) {
          moves.add(move);
          return answer.future;
        },
      ),
    );

    await tester.tap(find.byType(ConfigNavSlider));
    await configNavFrames(tester);
    expect(moves, [ConfigMove.nextConfig]);
    expect(configNavThumbAt(tester), closeTo(configNavTravel * 0.75, 1));

    answer.complete(false);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(configNavThumbAt(tester), closeTo(configNavTravel / 2, 1));
  });

  testWidgets('OK is the next config and holding OK the next group', (
    tester,
  ) async {
    configNavPhone(tester);
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(
        canGoBack: false,
        onMove: recordingMoves(moves, answer: false),
      ),
    );
    Focus.of(tester.element(configNavThumb)).requestFocus();
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();

    expect(moves, [ConfigMove.nextConfig, ConfigMove.nextGroup]);
  });

  testWidgets('a screen reader gets every move', (tester) async {
    configNavPhone(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      configNavHost(canGoBack: true, onMove: recordingMoves([])),
    );

    final node = tester.getSemantics(find.byType(ConfigNavSlider));
    expect(node.label, 'Next config');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    final actions = node.getSemanticsData().customSemanticsActionIds!.map(
      (id) => CustomSemanticsAction.getAction(id)!.label,
    );
    expect(
      actions,
      unorderedEquals(['Previous group', 'Previous config', 'Next group']),
    );
    semantics.dispose();
  });

  testWidgets('in Farsi the words follow the locale, the layout stays put', (
    tester,
  ) async {
    configNavPhone(tester);
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(
        canGoBack: true,
        onMove: recordingMoves(moves),
        locale: const Locale('fa'),
      ),
    );

    expect(find.text('کانفیگ بعدی', findRichText: true), findsOneWidget);
    final slider = tester.getRect(find.byType(ConfigNavSlider));
    final previous = tester.getRect(find.text('قبلی', findRichText: true));
    final group = tester.getRect(find.text('گروه', findRichText: true));
    expect(previous.center.dx, lessThan(slider.center.dx));
    expect(group.center.dx, greaterThan(slider.center.dx));

    await configNavSlide(tester, 0.5);
    expect(moves, [ConfigMove.nextGroup]);
  });
}
