// Holding the nav bar's info button opens the other one: the quick menu while
// a story waits, else the stories already seen. With a finger or a mouse, and
// with OK on a remote or Enter on a keyboard.

import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/nav_info_button_rig.dart';
import 'helpers/screen_reader.dart';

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

  Future<void> pump(WidgetTester tester, {required bool seen}) =>
      pumpInfoButton(
        tester,
        storage: FakeSecureStorage()
          ..values['story_marks'] = seen ? '{"seen":["c1"]}' : '{}',
        focus: focus,
        onOpenMenu: () => menuOpened++,
      );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(NavInfoButton.openingTime);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
  }

  Future<void> holdPointer(WidgetTester tester, PointerDeviceKind kind) async {
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(NavInfoButton)),
      kind: kind,
    );
    await tester.pump(const Duration(milliseconds: 1100));
    await pointer.up();
    await settle(tester);
  }

  /// As a keyboard sends it: repeats go on after the hold is noticed.
  Future<void> holdKey(WidgetTester tester, LogicalKeyboardKey key) async {
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(key);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyRepeatEvent(key);
    }
    await tester.sendKeyUpEvent(key);
    await settle(tester);
  }

  void expectMenuOnly() {
    expect(menuOpened, 1);
    expect(find.byType(StoryViewer), findsNothing);
    // The story still waits.
    expect(find.byType(StoryRing), findsOneWidget);
  }

  void expectSeenStories() {
    expect(menuOpened, 0);
    expect(find.byType(StoryViewer), findsOneWidget);
    expect(find.text(infoButtonTip.message), findsOneWidget);
  }

  final everywhere = TargetPlatformVariant.all(
    excluding: {TargetPlatform.fuchsia},
  );
  final holds = <(String, Future<void> Function(WidgetTester), TestVariant)>[
    ('a finger', (t) => holdPointer(t, PointerDeviceKind.touch), everywhere),
    ('a mouse', (t) => holdPointer(t, PointerDeviceKind.mouse), everywhere),
    ('Enter', (t) => holdKey(t, LogicalKeyboardKey.enter), everywhere),
    (
      'OK on a remote',
      (t) => holdKey(t, LogicalKeyboardKey.select),
      TargetPlatformVariant.only(TargetPlatform.android),
    ),
  ];
  for (final (name, hold, platforms) in holds) {
    testWidgets('$name: the menu while a story waits', (tester) async {
      await pump(tester, seen: false);
      await hold(tester);
      expectMenuOnly();
    }, variant: platforms);

    testWidgets('$name: the stories once they are seen', (tester) async {
      await pump(tester, seen: true);
      await hold(tester);
      expectSeenStories();
    }, variant: platforms);
  }

  testWidgets('a short OK still opens the story that waits', (tester) async {
    await pump(tester, seen: false);
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await settle(tester);
    expect(find.byType(StoryViewer), findsOneWidget);
    expect(menuOpened, 0);
  });

  testWidgets("a screen reader's menu has the quick menu too", (tester) async {
    await pump(tester, seen: false);
    chooseAction(tester, 'Stories', 'Quick Menu');
    await settle(tester);
    expectMenuOnly();
  });
}
