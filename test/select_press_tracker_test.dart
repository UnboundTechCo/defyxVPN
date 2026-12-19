import 'package:defyx_vpn/shared/widgets/select_press_tracker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late int longPresses;
  late bool active;
  late SelectPressTracker press;

  setUp(() {
    longPresses = 0;
    active = true;
    press = SelectPressTracker(
      onLongPress: () => longPresses++,
      isActive: () => active,
    );
  });

  tearDown(() => press.dispose());

  testWidgets('a quick press is short', (tester) async {
    press.keyDown();
    await tester.pump(const Duration(milliseconds: 100));
    expect(press.keyUp(), isTrue);
    expect(longPresses, 0);
  });

  testWidgets('holding past the timeout fires once and is not short', (
    tester,
  ) async {
    press.keyDown();
    await tester.pump(kLongPressTimeout);
    expect(longPresses, 1);
    press.keyRepeat();
    expect(longPresses, 1);
    expect(press.keyUp(), isFalse);
  });

  testWidgets('the first key repeat fires before the timeout', (tester) async {
    press.keyDown();
    press.keyRepeat();
    expect(longPresses, 1);
    await tester.pump(kLongPressTimeout);
    expect(longPresses, 1);
  });

  testWidgets('nothing fires once the owner is gone', (tester) async {
    press.keyDown();
    active = false;
    await tester.pump(kLongPressTimeout);
    expect(longPresses, 0);
  });

  testWidgets('reset drops a pending long press', (tester) async {
    press.keyDown();
    press.reset();
    await tester.pump(kLongPressTimeout);
    expect(longPresses, 0);
    expect(press.keyUp(), isFalse);
  });
}
