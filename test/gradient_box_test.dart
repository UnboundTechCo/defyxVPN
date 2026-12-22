import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF18181E), Color(0xFF21AD86)],
);

void main() {
  testWidgets('paints its gradient over the whole box, not anti-aliased', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Center(
        child: SizedBox(
          width: 120,
          height: 80,
          child: GradientBox(gradient: _gradient),
        ),
      ),
    );

    expect(
      find.byType(GradientBox),
      paints..something((method, arguments) {
        if (method != #drawRect) return false;
        final paint = arguments[1] as Paint;
        return arguments[0] == const Rect.fromLTWH(0, 0, 120, 80) &&
            paint.shader != null &&
            !paint.isAntiAlias;
      }),
    );
  });

  testWidgets('takes the size a DecoratedBox would', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: GradientBox(
          gradient: _gradient,
          child: SizedBox(width: 50, height: 30),
        ),
      ),
    );
    expect(tester.getSize(find.byType(GradientBox)), const Size(50, 30));

    await tester.pumpWidget(
      const Center(
        child: SizedBox(
          width: 70,
          height: 40,
          child: GradientBox(gradient: _gradient),
        ),
      ),
    );
    expect(tester.getSize(find.byType(GradientBox)), const Size(70, 40));
  });
}
