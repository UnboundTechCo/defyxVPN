// The chat card's edges (Figma): one chevron, at the top start corner, and
// under the text field "AI Answers can be wrong!" with an underlined
// "More details" that has no icon.

import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_collapse_button.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/assistant_panel_harness.dart';
import 'helpers/fake_assistant_chat.dart';

final _close = find.byKey(const ValueKey('assistant-close'));
final _moreDetails = find.byKey(const ValueKey('chat-more-details'));

Finder get _chevrons => find.byWidgetPredicate(
  (w) =>
      w is Icon &&
      (w.icon == Icons.keyboard_arrow_down_rounded ||
          w.icon == Icons.keyboard_arrow_up_rounded),
);

void main() {
  setUp(() {
    AssistantLayer.debugReset();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('"More details" has no chevron: the chat keeps one, to '
      'close it', (tester) async {
    // Without onClose the card has no close chevron, so none is left.
    await pumpAssistantPanel(tester, api: FakeAssistantChatApi(chatOf([])));
    expect(_chevrons, findsNothing);
  });

  for (final (direction, atStart) in [
    (TextDirection.ltr, 'left'),
    (TextDirection.rtl, 'right'),
  ]) {
    testWidgets('the close chevron sits at the $atStart', (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Directionality(
              textDirection: direction,
              child: Scaffold(body: ChatCollapseButton(onTap: () {})),
            ),
          ),
        ),
      );
      final x = tester.getCenter(_close).dx;
      direction == TextDirection.ltr
          ? expect(x, lessThan(393 / 3))
          : expect(x, greaterThan(393 * 2 / 3));
    });
  }

  testWidgets('"AI Answers can be wrong!" comes before an underlined '
      '"More details"', (tester) async {
    await pumpAssistantPanel(tester, api: FakeAssistantChatApi(chatOf([])));
    final note = find.text('AI Answers can be wrong!');
    expect(note, findsOneWidget);
    final link = find.descendant(
      of: _moreDetails,
      matching: find.text('More details'),
    );
    expect(
      tester.getRect(note).right,
      lessThanOrEqualTo(tester.getRect(link).left),
    );
    expect(
      tester.widget<Text>(link).style!.decoration,
      TextDecoration.underline,
    );
    expect(
      find.descendant(of: _moreDetails, matching: find.byType(Icon)),
      findsNothing,
    );
  });
}
