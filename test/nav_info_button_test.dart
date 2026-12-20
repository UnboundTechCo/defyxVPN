// The nav bar's info button: with a story not seen yet it wears the ring
// and opens the stories; once all are seen it opens the quick menu again.

import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';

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

  Future<void> pump(WidgetTester tester, FakeSecureStorage storage) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
          selectedHintsProvider.overrideWith((ref) async => [_tip]),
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
}
