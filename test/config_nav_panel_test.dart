// The config navigator by touch: where the thumb is let go picks the move.

import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_slider.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/config_nav_harness.dart';

void main() {
  testWidgets('names the moves, PRV only with somewhere to go back', (
    tester,
  ) async {
    configNavPhone(tester);
    await tester.pumpWidget(
      configNavHost(canGoBack: false, onMove: recordingMoves([])),
    );

    expect(find.text('NEXT CONFIG', findRichText: true), findsOneWidget);
    expect(find.text('OR', findRichText: true), findsOneWidget);
    expect(find.text('GROUP', findRichText: true), findsOneWidget);
    expect(find.text('PRV', findRichText: true), findsNothing);
    expect(configNavThumbAt(tester), closeTo(configNavHome, 1));

    await tester.pumpWidget(
      configNavHost(canGoBack: true, onMove: recordingMoves([])),
    );
    await tester.pumpAndSettle();

    expect(find.text('PRV', findRichText: true), findsOneWidget);
    expect(configNavThumbAt(tester), closeTo(configNavHome, 1));
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('at home the thumb covers no words in $locale', (tester) async {
      configNavPhone(tester);
      await tester.pumpWidget(
        configNavHost(
          canGoBack: true,
          onMove: recordingMoves([]),
          locale: locale,
        ),
      );

      final l10n = lookupAppLocalizations(locale);
      final thumb = tester.getRect(configNavThumb);
      Rect words(String text) =>
          tester.getRect(find.text(text, findRichText: true));
      expect(words(l10n.configNavPrevious).right, lessThan(thumb.left));
      for (final text in [
        l10n.nextConfig(l10n.nextConfigAction),
        l10n.configNavGroup,
      ]) {
        expect(words(text).left, greaterThan(thumb.right), reason: text);
      }
    });
  }

  testWidgets('the light end of the track is where the next group starts', (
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

    // The thumb's middle just short of the light end, then just over it.
    final light = tester.getRect(find.byKey(ConfigNavTrack.groupZoneKey)).left;
    for (final past in [-4.0, 4.0]) {
      final from = tester.getCenter(configNavThumb);
      await configNavSlide(tester, (light + past - from.dx) / configNavTravel);
      await tester.pumpAndSettle();
    }

    expect(moves, [ConfigMove.nextConfig, ConfigMove.nextGroup]);
  });

  testWidgets('without PRV the thumb can not be dragged to the left', (
    tester,
  ) async {
    configNavPhone(tester);
    final moves = <ConfigMove>[];
    await tester.pumpWidget(
      configNavHost(canGoBack: false, onMove: recordingMoves(moves)),
    );

    final gesture = await tester.startGesture(tester.getCenter(configNavThumb));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(
      configNavThumbAt(tester),
      closeTo(configNavHome, 1),
      reason: 'while held',
    );
    await gesture.up();
    await tester.pumpAndSettle();

    expect(moves, isEmpty);
    expect(configNavThumbAt(tester), closeTo(configNavHome, 1));
  });

  for (final (canGoBack, share, expected) in [
    (false, 0.45, ConfigMove.nextConfig),
    (false, 0.8, ConfigMove.nextGroup),
    (true, 0.45, ConfigMove.nextConfig),
    (true, 0.8, ConfigMove.nextGroup),
    (true, -0.18, ConfigMove.previousConfig),
  ]) {
    testWidgets('a slide of $share${canGoBack ? ' beside PRV' : ''} '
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
    expect(configNavThumbAt(tester), closeTo(configNavHome, 1));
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
