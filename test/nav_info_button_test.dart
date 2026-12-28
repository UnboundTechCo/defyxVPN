// The nav bar's info button: with a story not seen yet it wears the ring
// and opens the stories; once all are seen it opens the quick menu again.

import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/story_fixtures.dart';

const _tip = Hint(message: 'Use split tunnel for one app.', campaign: 'c1');

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  late int menuOpened;
  late FocusNode focus;

  setUp(() {
    menuOpened = 0;
    focus = FocusNode();
    addTearDown(focus.dispose);
  });

  Future<void> pump(
    WidgetTester tester,
    FakeSecureStorage storage, {
    List<Hint> hints = const [_tip],
    bool haptics = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
          hapticsProvider.overrideWith(() => FakeHaptics(on: haptics)),
          selectedHintsProvider.overrideWith((ref) async => hints),
        ],
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(
                child: NavInfoButton(
                  focusNode: focus,
                  onOpenMenu: () => menuOpened++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a new story: ring, then the stories, then the menu', (
    tester,
  ) async {
    await pump(tester, FakeSecureStorage());
    expect(find.byType(StoryRing), findsOneWidget);
    expect(find.bySemanticsLabel('Stories'), findsOneWidget);

    await tester.tap(find.byType(NavInfoButton));
    await tester.pump(NavInfoButton.openingTime);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(StoryViewer), findsOneWidget);
    expect(menuOpened, 0);

    // Watched to the end: the viewer closes and the ring is gone.
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(find.byType(StoryViewer), findsNothing);
    expect(find.byType(StoryRing), findsNothing);

    await tester.tap(find.byType(NavInfoButton));
    await tester.pump();
    expect(menuOpened, 1);
  });

  testWidgets('all stories seen: no ring, the menu opens', (tester) async {
    final storage = FakeSecureStorage()
      ..values['story_marks'] = '{"seen":["c1"]}';
    await pump(tester, storage);
    expect(find.byType(StoryRing), findsNothing);
    await tester.tap(find.byType(NavInfoButton));
    await tester.pump();
    expect(menuOpened, 1);
    expect(find.byType(StoryViewer), findsNothing);
  });

  group('held for a second', () {
    Future<void> hold(WidgetTester tester, Duration time) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(NavInfoButton)),
      );
      await tester.pump(time);
      await finger.up();
      await tester.pump(NavInfoButton.openingTime);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
    }

    FakeSecureStorage marked(String marks) =>
        FakeSecureStorage()..values['story_marks'] = marks;
    const long = Duration(milliseconds: 1100);

    testWidgets('it opens the stories already seen', (tester) async {
      await pump(tester, marked('{"seen":["c1"]}'));
      await hold(tester, long);
      expect(find.byType(StoryViewer), findsOneWidget);
      expect(find.text(_tip.message), findsOneWidget);
      expect(menuOpened, 0);
    });

    for (final on in [true, false]) {
      testWidgets('it opens ${on ? 'with one light' : 'without a'} pulse when '
          'Haptic Feedback is ${on ? 'on' : 'off'}', (tester) async {
        final pulses = <Object?>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            pulses.add(call.arguments);
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await pump(tester, marked('{"seen":["c1"]}'), haptics: on);
        await hold(tester, long);
        expect(find.byType(StoryViewer), findsOneWidget);
        expect(pulses, on ? ['HapticFeedbackType.lightImpact'] : isEmpty);
      });
    }

    testWidgets('a story just watched opens again', (tester) async {
      await pump(tester, FakeSecureStorage());
      await tester.tap(find.byType(NavInfoButton));
      await tester.pump(NavInfoButton.openingTime);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewer), findsNothing);

      await hold(tester, long);
      expect(find.byType(StoryViewer), findsOneWidget);
      expect(find.text(_tip.message), findsOneWidget);
      expect(menuOpened, 0);
    });

    testWidgets('a shorter press opens the menu', (tester) async {
      await pump(tester, marked('{"seen":["c1"]}'));
      await hold(tester, const Duration(milliseconds: 900));
      expect(find.byType(StoryViewer), findsNothing);
      expect(menuOpened, 1);
    });

    for (final (name, marks, hints) in [
      ('none seen yet', '{}', const [_tip]),
      ('the seen one is muted', '{"seen":["c1"],"muted":["c1"]}', const [_tip]),
      ('the seen one is no longer listed', '{"seen":["c1"]}', const <Hint>[]),
    ]) {
      testWidgets('nothing opens: $name', (tester) async {
        await pump(tester, marked(marks), hints: hints);
        await hold(tester, long);
        expect(find.byType(StoryViewer), findsNothing);
        expect(menuOpened, 0);
      });
    }
  });
}
