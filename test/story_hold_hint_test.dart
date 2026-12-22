// The "Hold to pause" hint, which shows once per install.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/story_fixtures.dart';

final _a = storyWithLook(StoryLook.yellow, splitTunnelTip);
final _b = storyWithLook(StoryLook.grey, 'Safer. More private.');
final _hint = find.text('Hold to pause');

Future<void> _pump(
  WidgetTester tester,
  FakeSecureStorage storage, {
  bool haptics = true,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    storyViewerHost(stories: [_a, _b], storage: storage, haptics: haptics),
  );
  await tester.pump();
}

void main() {
  /// Runs the clock in steps, as frames do.
  Future<void> run(WidgetTester tester, Duration time) async {
    const step = Duration(milliseconds: 100);
    for (var t = Duration.zero; t < time; t += step) {
      await tester.pump(step);
    }
  }

  testWidgets('the hint comes 1.5 s into the story, goes a few seconds later '
      'and never shows again', (tester) async {
    final storage = FakeSecureStorage();
    await _pump(tester, storage);
    await run(tester, const Duration(milliseconds: 1400));
    expect(_hint, findsNothing);
    expect(storage.values[storyMarksKey], isNot(contains('pauseHintShown":t')));

    await run(tester, const Duration(milliseconds: 200));
    expect(_hint, findsOneWidget);
    expect(storage.values[storyMarksKey], contains('"pauseHintShown":true'));

    await run(tester, const Duration(seconds: 3));
    expect(_hint, findsNothing);

    // The app is opened again.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, storage);
    await run(tester, const Duration(seconds: 4));
    expect(_hint, findsNothing);
  });

  for (final on in [true, false]) {
    testWidgets(
      'the hint is there at once, ${on ? 'with a light' : 'without a'}'
      ' tick when Haptic Feedback is ${on ? 'on' : 'off'}',
      (tester) async {
        final ticks = <Object?>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            ticks.add(call.arguments);
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await _pump(tester, FakeSecureStorage(), haptics: on);
        await run(tester, const Duration(milliseconds: 1400));
        expect(ticks, isEmpty);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();
        expect(_hint, findsOneWidget);
        // Fully shown in its place on its first frame.
        expect(
          find.ancestor(of: _hint, matching: find.byType(AnimatedSwitcher)),
          findsNothing,
        );
        final place = tester.getRect(_hint);
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.getRect(_hint), place);
        expect(ticks, on ? ['HapticFeedbackType.selectionClick'] : isEmpty);
      },
    );
  }

  testWidgets('holding the story while the hint shows takes it away', (
    tester,
  ) async {
    final storage = FakeSecureStorage();
    await _pump(tester, storage);
    await run(tester, const Duration(milliseconds: 1700));
    expect(_hint, findsOneWidget);

    final hold = await tester.startGesture(const Offset(300, 400));
    await run(tester, const Duration(seconds: 1));
    expect(_hint, findsNothing);
    expect(storage.values[storyMarksKey], contains('"pauseLearned":true'));
    await hold.up();
    await tester.pump();
  });

  testWidgets('no hint once the user has learned to hold', (tester) async {
    await _pump(tester, storageWithPauseLearned());
    await run(tester, const Duration(seconds: 4));
    expect(_hint, findsNothing);
  });

  testWidgets('a story left early keeps the hint for the next one', (
    tester,
  ) async {
    await _pump(tester, FakeSecureStorage());
    await run(tester, const Duration(seconds: 1));
    await tester.tapAt(const Offset(300, 400));
    await run(tester, const Duration(seconds: 1));
    expect(find.text('Safer. More private.'), findsOneWidget);
    expect(_hint, findsNothing);
    await run(tester, const Duration(milliseconds: 700));
    expect(_hint, findsOneWidget);
  });
}
