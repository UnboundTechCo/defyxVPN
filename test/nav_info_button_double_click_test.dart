// While a story waits, the nav bar's info button opens the stories. The quick
// menu is then a double click away, and the story stays unseen.

import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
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

  Future<void> pump(WidgetTester tester) => pumpInfoButton(
    tester,
    storage: FakeSecureStorage(),
    focus: focus,
    onOpenMenu: () => menuOpened++,
  );

  Future<void> expectMenuOnly(WidgetTester tester) async {
    expect(menuOpened, 1);
    // Well after the stories would have opened.
    await tester.pump(NavInfoButton.openingTime * 2);
    await tester.pump(const Duration(milliseconds: 300));
    expect(menuOpened, 1);
    expect(find.byType(StoryViewer), findsNothing);
    expect(find.byType(StoryRing), findsOneWidget);
  }

  testWidgets('a double click opens the menu', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(NavInfoButton));
    await tester.pump(const Duration(milliseconds: 250));
    expect(menuOpened, 0);
    await tester.tap(find.byType(NavInfoButton));
    await tester.pump();
    await expectMenuOnly(tester);

    // The next single click is about the stories again.
    await tester.tap(find.byType(NavInfoButton));
    await tester.pump(NavInfoButton.openingTime);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(StoryViewer), findsOneWidget);
    expect(menuOpened, 1);
  });

  testWidgets('OK twice on a remote opens the menu', (tester) async {
    await pump(tester);
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    await expectMenuOnly(tester);
  });

  testWidgets("a screen reader's menu has it too", (tester) async {
    await pump(tester);
    chooseAction(tester, 'Stories', 'Quick Menu');
    await tester.pump();
    await expectMenuOnly(tester);
  });

  testWidgets('leaving while the stories open', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(NavInfoButton));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(NavInfoButton.openingTime);
    expect(tester.takeException(), isNull);
  });
}
