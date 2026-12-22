// When a story's clock starts, and the "Hold to pause" hint that shows once
// per install.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/show_stories.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_progress_bars.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/story_fixtures.dart';

final _a = storyWithLook(StoryLook.yellow, splitTunnelTip);
final _b = storyWithLook(StoryLook.grey, 'Safer. More private.');
final _hint = find.text('Hold to pause');

Future<void> _pump(WidgetTester tester, FakeSecureStorage storage) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(storyViewerHost(stories: [_a, _b], storage: storage));
  await tester.pump();
}

/// How far the first story's bar has filled.
double _firstBarFilled(WidgetTester tester) => tester
    .widgetList<FractionallySizedBox>(
      find.descendant(
        of: find.byType(StoryProgressBars),
        matching: find.byType(FractionallySizedBox),
      ),
    )
    .first
    .widthFactor!;

void main() {
  /// Runs the clock in steps, as frames do.
  Future<void> run(WidgetTester tester, Duration time) async {
    const step = Duration(milliseconds: 100);
    for (var t = Duration.zero; t < time; t += step) {
      await tester.pump(step);
    }
  }

  testWidgets('the hint comes 3 s into the story, goes a few seconds later '
      'and never shows again', (tester) async {
    final storage = FakeSecureStorage();
    await _pump(tester, storage);
    await run(tester, const Duration(milliseconds: 2800));
    expect(_hint, findsNothing);
    expect(storage.values[storyMarksKey], isNot(contains('pauseHintShown":t')));

    await run(tester, const Duration(milliseconds: 600));
    expect(_hint, findsOneWidget);
    expect(storage.values[storyMarksKey], contains('"pauseHintShown":true'));

    await run(tester, const Duration(milliseconds: 3400));
    expect(_hint, findsNothing);

    // The app is opened again.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, storage);
    await run(tester, const Duration(seconds: 4));
    expect(_hint, findsNothing);
  });

  testWidgets('holding the story while the hint shows takes it away', (
    tester,
  ) async {
    final storage = FakeSecureStorage();
    await _pump(tester, storage);
    await run(tester, const Duration(milliseconds: 3400));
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
    await run(tester, const Duration(seconds: 2));
    await tester.tapAt(const Offset(300, 400));
    await run(tester, const Duration(seconds: 2));
    expect(find.text('Safer. More private.'), findsOneWidget);
    expect(_hint, findsNothing);
    await run(tester, const Duration(milliseconds: 1400));
    expect(_hint, findsOneWidget);
  });

  testWidgets('a story keeps its time when the system turns animations off '
      '(Android: Remove animations, animation scale off)', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, storageWithPauseLearned());

    await run(tester, _a.duration - const Duration(milliseconds: 500));
    expect(find.text(splitTunnelTip), findsOneWidget);
    await run(tester, const Duration(seconds: 1));
    expect(find.text('Safer. More private.'), findsOneWidget);
  });

  testWidgets('no time runs while the stories come in', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageProvider.overrideWithValue(FakeSecureStorage()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showStories(context, stories: [_a, _b]),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    // Halfway through the 250 ms the page takes to come in: no time used.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_firstBarFilled(tester), 0);

    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_firstBarFilled(tester), greaterThan(0));
    expect(find.text(splitTunnelTip), findsOneWidget);
  });
}
