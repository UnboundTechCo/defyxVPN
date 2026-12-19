import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/dpad_move_keys.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/method_title.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

KeyEvent _down(LogicalKeyboardKey key) => KeyDownEvent(
  physicalKey: PhysicalKeyboardKey.keyA,
  logicalKey: key,
  timeStamp: Duration.zero,
);

KeyEvent _up(LogicalKeyboardKey key) => KeyUpEvent(
  physicalKey: PhysicalKeyboardKey.keyA,
  logicalKey: key,
  timeStamp: Duration.zero,
);

void main() {
  group('methodTitle', () {
    test('upper-cases short names as they are', () {
      expect(methodTitle('warp'), 'WARP');
    });

    test('cuts long names and isolates them', () {
      final title = methodTitle('a' * (methodTitleMaxLength + 5));
      expect(title.startsWith('\u2068'), isTrue);
      expect(title.endsWith('...\u2069'), isTrue);
    });
  });

  group('handleDpadMoveKeys', () {
    late List<int> moves;
    late int ends;

    KeyEventResult handle(KeyEvent event, {bool isMoving = true}) =>
        handleDpadMoveKeys(
          event,
          isMoving: isMoving,
          onMove: moves.add,
          onMoveEnd: () => ends++,
        );

    setUp(() {
      moves = [];
      ends = 0;
    });

    test('ignores every key when not moving', () {
      expect(
        handle(_down(LogicalKeyboardKey.arrowUp), isMoving: false),
        KeyEventResult.ignored,
      );
      expect(moves, isEmpty);
    });

    test('Up and Down move by one; key-up only keeps focus', () {
      expect(handle(_down(LogicalKeyboardKey.arrowUp)), KeyEventResult.handled);
      expect(
        handle(_down(LogicalKeyboardKey.arrowDown)),
        KeyEventResult.handled,
      );
      expect(handle(_up(LogicalKeyboardKey.arrowDown)), KeyEventResult.handled);
      expect(moves, [-1, 1]);
    });

    test('Left and Right are held but do not move', () {
      expect(
        handle(_down(LogicalKeyboardKey.arrowLeft)),
        KeyEventResult.handled,
      );
      expect(moves, isEmpty);
    });

    test('OK ends the move on key down only', () {
      expect(handle(_down(LogicalKeyboardKey.select)), KeyEventResult.handled);
      expect(handle(_up(LogicalKeyboardKey.select)), KeyEventResult.handled);
      expect(ends, 1);
    });

    test('other keys are ignored', () {
      expect(handle(_down(LogicalKeyboardKey.keyQ)), KeyEventResult.ignored);
    });
  });
}
