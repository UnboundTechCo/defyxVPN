import 'package:defyx_vpn/shared/services/animation_service.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnimationService.conditionalRepeat', () {
    test('leaves a zero-duration controller still instead of throwing', () {
      // Made on low battery: adjustDuration gave it Duration.zero.
      final controller = AnimationController(
        vsync: const _TestVSync(),
        duration: Duration.zero,
      );
      addTearDown(controller.dispose);

      expect(
        () => AnimationService().conditionalRepeat(controller, reverse: true),
        returnsNormally,
      );
      expect(controller.isAnimating, isFalse);
    });

    test('repeats a controller that has a duration', () {
      final controller = AnimationController(
        vsync: const _TestVSync(),
        duration: const Duration(milliseconds: 500),
      );
      addTearDown(controller.dispose);

      AnimationService().conditionalRepeat(controller);
      expect(controller.isAnimating, isTrue);
      controller.stop();
    });
  });
}

class _TestVSync implements TickerProvider {
  const _TestVSync();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
