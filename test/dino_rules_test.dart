import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_jump.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DinoRules', () {
    test('score is a tenth of the distance, rounded down', () {
      expect(DinoRules.scoreFor(0), 0);
      expect(DinoRules.scoreFor(99.9), 9);
      expect(DinoRules.scoreFor(1000), 100);
    });

    test('speed steps up only at multiples of 100', () {
      expect(DinoRules.speedFor(0), isNull);
      expect(DinoRules.speedFor(99), isNull);
      expect(DinoRules.speedFor(100), 320);
      expect(DinoRules.speedFor(300), 360);
    });

    test('digits are zero-padded to five', () {
      expect(DinoRules.digitsOf(0), [0, 0, 0, 0, 0]);
      expect(DinoRules.digitsOf(42), [0, 0, 0, 4, 2]);
      expect(DinoRules.digitsOf(123456), [1, 2, 3, 4, 5, 6]);
    });

    test('cloud count follows the 40/30/20/10 split', () {
      expect(DinoRules.cloudCountFor(0), 1);
      expect(DinoRules.cloudCountFor(0.39), 1);
      expect(DinoRules.cloudCountFor(0.4), 2);
      expect(DinoRules.cloudCountFor(0.7), 3);
      expect(DinoRules.cloudCountFor(0.9), 4);
    });

    test('cloud interval spans 1.5 to 6 seconds', () {
      expect(DinoRules.cloudIntervalFor(0), 1.5);
      expect(DinoRules.cloudIntervalFor(1), 6);
    });
  });

  group('DinoJump', () {
    test('a tap jump rises, then lands on the ground', () {
      final jump = DinoJump()..launch();
      var y = 100.0;
      y = jump.step(0.01, y, 100);
      expect(y, lessThan(100));
      for (var i = 0; i < 100 && jump.isJumping; i++) {
        y = jump.step(0.01, y, 100);
      }
      expect(jump.isJumping, isFalse);
      expect(y, 100);
      expect(jump.velocityY, 0);
    });

    test('holding softens gravity for at most maxJumpTime', () {
      final held = DinoJump()..press();
      final tapped = DinoJump()..launch();
      held.step(0.05, 100, 100);
      tapped.step(0.05, 100, 100);
      expect(held.velocityY, lessThan(tapped.velocityY));
      expect(held.currentJumpTime, closeTo(0.05, 1e-9));

      for (var i = 0; i < 10; i++) {
        held.step(0.05, 0, 100);
      }
      expect(held.currentJumpTime, lessThan(DinoJump.maxJumpTime + 0.05));
    });

    test('release and reset', () {
      final jump = DinoJump()..press();
      jump.release();
      expect(jump.isTouching, isFalse);
      jump.reset();
      expect(jump.isJumping, isFalse);
      expect(jump.velocityY, 0);
    });
  });
}
