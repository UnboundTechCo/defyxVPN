import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _background(BackgroundTone tone) => MaterialApp(
  home: MainScreenBackground(tone: tone, child: const SizedBox.expand()),
);

Gradient _painted(WidgetTester tester) =>
    tester.widget<GradientBox>(find.byType(GradientBox)).gradient;

void main() {
  testWidgets('fills the screen through a GradientBox', (tester) async {
    await tester.pumpWidget(_background(BackgroundTone.connected));

    expect(
      tester.getSize(find.byType(GradientBox)),
      tester.view.physicalSize / tester.view.devicePixelRatio,
    );
  });

  testWidgets('blends into a new tone over 400 ms, eased', (tester) async {
    await tester.pumpWidget(_background(BackgroundTone.readyToConnect));
    final from = _painted(tester);

    await tester.pumpWidget(_background(BackgroundTone.connected));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final halfway = _painted(tester);

    await tester.pump(const Duration(milliseconds: 300));
    final to = _painted(tester);
    // Settled: nothing on the background asks for frames any more.
    expect(tester.binding.hasScheduledFrame, isFalse);

    // It ended on the new tone, passing halfway between the two.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_background(BackgroundTone.connected));
    expect(_painted(tester), to);
    expect(to, isNot(from));
    expect(halfway, Gradient.lerp(from, to, Curves.easeInOut.transform(0.5)));
  });
}
