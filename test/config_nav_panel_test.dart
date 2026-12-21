// The config navigator by touch: where the thumb is let go picks the move.

import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_slider.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/config_nav_harness.dart';

/// PRV's own colour; null when it takes the white of the other words.
Color? _previousColor(WidgetTester tester) {
  final previous = tester.widget<Text>(
    find.byWidgetPredicate(
      (widget) => widget is Text && widget.textSpan?.toPlainText() == 'PRV',
    ),
  );
  return (previous.textSpan! as TextSpan).style?.color;
}

void main() {
  testWidgets('names the moves, PRV greyed out with nowhere to go back', (
    tester,
  ) async {
    configNavPhone(tester);
    await tester.pumpWidget(
      configNavHost(canGoBack: false, onMove: recordingMoves([])),
    );

    expect(find.text('NEXT CONFIG', findRichText: true), findsOneWidget);
    expect(find.text('OR', findRichText: true), findsOneWidget);
    expect(find.text('GROUP', findRichText: true), findsOneWidget);
    expect(find.text('PRV', findRichText: true), findsOneWidget);
    expect(_previousColor(tester), ConfigNavColors.off);
    expect(configNavThumbAt(tester), closeTo(0, 1));

    await tester.pumpWidget(
      configNavHost(canGoBack: true, onMove: recordingMoves([])),
    );
    await tester.pumpAndSettle();

    expect(_previousColor(tester), isNull, reason: 'white, as the others');
    expect(configNavThumbAt(tester), closeTo(configNavTravel / 2, 1));
  });

  testWidgets('a greyed out PRV goes nowhere', (tester) async {
    configNavPhone(tester);
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(canGoBack: false, onMove: recordingMoves(moves)),
    );

    await configNavSlide(tester, -0.5);

    expect(moves, isEmpty);
    expect(configNavThumbAt(tester), closeTo(0, 1));
  });

  for (final (canGoBack, share, expected) in [
    (false, 0.5, ConfigMove.nextConfig),
    (false, 1.0, ConfigMove.nextGroup),
    (true, 0.25, ConfigMove.nextConfig),
    (true, 0.5, ConfigMove.nextGroup),
    (true, -0.25, ConfigMove.previousConfig),
    (true, -0.5, ConfigMove.previousGroup),
  ]) {
    testWidgets('a slide of $share${canGoBack ? ' from the middle' : ''} '
        'is ${expected.name}', (tester) async {
      configNavPhone(tester);
      final moves = <ConfigMove>[];
      await tester.pumpWidget(
        configNavHost(canGoBack: canGoBack, onMove: recordingMoves(moves)),
      );

      await configNavSlide(tester, share);

      expect(moves, [expected]);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(ConfigNavSlider));
      await configNavFrames(tester);
      expect(moves, [expected], reason: 'one move at a time');
    });
  }

  testWidgets('a short slide goes home without a move', (tester) async {
    configNavPhone(tester);
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(canGoBack: true, onMove: recordingMoves(moves)),
    );

    await configNavSlide(tester, 0.08);

    expect(moves, isEmpty);
    expect(configNavThumbAt(tester), closeTo(configNavTravel / 2, 1));
  });

  testWidgets('a flick is a config move', (tester) async {
    configNavPhone(tester);
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(canGoBack: true, onMove: recordingMoves(moves)),
    );

    // 40 px at 1000 px/s, a move every 8 ms: let go about 16 px past the
    // touch slop, nearer home than any stop, the flick carries it on.
    final gesture = await tester.startGesture(tester.getCenter(configNavThumb));
    var at = Duration.zero;
    for (var i = 0; i < 5; i++) {
      at += const Duration(milliseconds: 8);
      await gesture.moveBy(const Offset(-8, 0), timeStamp: at);
    }
    await gesture.up(timeStamp: at);
    await configNavFrames(tester);

    expect(moves, [ConfigMove.previousConfig]);
  });
}
