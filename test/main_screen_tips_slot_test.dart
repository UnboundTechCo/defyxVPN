import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_tips_slot.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _card = ValueKey('card');

/// The tips card's rect on a 393x852 phone.
Future<Rect> _place(WidgetTester tester, {required bool beside}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (_, _) => MaterialApp(
        home: Stack(
          children: [
            const SizedBox.expand(),
            MainScreenTipsSlot(
              besideAssistant: beside,
              child: const SizedBox(key: _card, height: 80),
            ),
          ],
        ),
      ),
    ),
  );
  return tester.getRect(find.byKey(_card));
}

void main() {
  testWidgets('beside the assistant button, level with its bottom', (
    tester,
  ) async {
    final card = await _place(tester, beside: true);
    final context = tester.element(find.byKey(_card));
    expect(card.left, 24);
    expect(card.right, 393 - NavBarMetrics.assistantButtonStrip);
    expect(card.bottom, 852 - NavBarMetrics.assistantButtonBottom(context));
  });

  testWidgets('full width while the button is hidden, as on standby', (
    tester,
  ) async {
    final card = await _place(tester, beside: false);
    final context = tester.element(find.byKey(_card));
    expect(card.left, 24);
    expect(card.right, 393 - 24);
    expect(card.bottom, 852 - NavBarMetrics.coveredHeight(context) - 15);
  });
}
